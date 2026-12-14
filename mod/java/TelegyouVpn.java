package org.telegram.ui;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;

import org.json.JSONArray;
import org.telegram.messenger.AndroidUtilities;
import org.telegram.messenger.ApplicationLoader;
import org.telegram.messenger.MessagesController;
import org.telegram.messenger.NotificationCenter;
import org.telegram.messenger.SharedConfig;
import org.telegram.messenger.UserConfig;
import org.telegram.tgnet.ConnectionsManager;
import org.telegram.tgnet.RequestTimeDelegate;
import org.telegram.utils.proxy.ProxySettings;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;

/**
 * Telegyou VPN: собственные серверы Telegyou одной кнопкой.
 *
 * Серверы перечислены в файле vpn/servers.txt в репозитории (ссылки вида
 * https://t.me/proxy?server=...&port=443&secret=ee...). Мод скачивает свежий список,
 * проверяет каждый сервер настоящим подключением Telegram, включает самые быстрые
 * и оставляет автосмену, если какой-то сервер перестанет отвечать.
 * Если список не скачался, берётся последний удачный или встроенный при сборке.
 */
public class TelegyouVpn {

    private static final String[] SOURCES = {
            "https://raw.githubusercontent.com/faermeng-design/Telegyou/master/vpn/servers.txt",
            "https://cdn.jsdelivr.net/gh/faermeng-design/Telegyou@master/vpn/servers.txt"
    };

    /** Заполняется при сборке из vpn/servers.txt (mod/096-telegyou-vpn.sh). */
    private static final String[] BUILTIN = {
            /*TELEGYOU_VPN_BUILTIN*/
    };

    private static final int MAX_SERVERS = 20;
    private static final int KEEP = 5;
    private static final long CHECK_TIMEOUT_MS = 15000;

    public interface Listener {
        /**
         * @param connected сколько серверов включено (0 = не получилось)
         * @param bestMs    время ответа лучшего сервера
         * @param hadServers был ли вообще список серверов
         */
        void done(int connected, long bestMs, boolean hadServers);
    }

    private static final class Candidate {
        final ProxySettings settings;
        long real = -1;

        Candidate(ProxySettings settings) {
            this.settings = settings;
        }
    }

    private static boolean busy;

    private static SharedPreferences store() {
        return ApplicationLoader.applicationContext.getSharedPreferences("telegyou_vpn", Context.MODE_PRIVATE);
    }

    private static String key(ProxySettings s) {
        return s.getType() + ":" + s.getAddress() + ":" + s.getPort() + ":" + s.getSecret();
    }

    private static HashSet<String> added() {
        HashSet<String> out = new HashSet<>();
        try {
            JSONArray a = new JSONArray(store().getString("added", "[]"));
            for (int i = 0; i < a.length(); i++) {
                out.add(a.getString(i));
            }
        } catch (Throwable ignored) {
        }
        return out;
    }

    public static boolean isBusy() {
        return busy;
    }

    /** Включён ли сейчас прокси, который поставил Telegyou VPN. */
    public static boolean isOn() {
        try {
            SharedPreferences sp = MessagesController.getGlobalMainSettings();
            if (!sp.getBoolean("proxy_enabled", false)) {
                return false;
            }
            ProxySettings cur = ProxySettings.fromSharedPreferences(sp);
            return cur != null && cur.isValid() && added().contains(key(cur));
        } catch (Throwable t) {
            return false;
        }
    }

    public static long lastPing() {
        try {
            return store().getLong("ping", -1);
        } catch (Throwable t) {
            return -1;
        }
    }

    /** Вызывать из главного потока. */
    public static void enable(final Listener listener) {
        if (busy) {
            return;
        }
        busy = true;
        new Thread(new Runnable() {
            @Override
            public void run() {
                List<Candidate> all = new ArrayList<>();
                try {
                    all = collect();
                } catch (Throwable ignored) {
                }
                final List<Candidate> list = all;
                AndroidUtilities.runOnUIThread(new Runnable() {
                    @Override
                    public void run() {
                        if (list.isEmpty()) {
                            busy = false;
                            listener.done(0, -1, false);
                        } else {
                            verify(list, listener);
                        }
                    }
                });
            }
        }, "telegyou-vpn").start();
    }

    /** Выключает прокси Telegyou VPN. Серверы остаются в списке прокси Telegram. */
    public static void disable() {
        try {
            SharedPreferences.Editor e = MessagesController.getGlobalMainSettings().edit();
            e.putBoolean("proxy_enabled", false);
            e.commit();
            ConnectionsManager.setProxySettings(false, null);
            NotificationCenter.getGlobalInstance().postNotificationName(NotificationCenter.proxySettingsChanged);
        } catch (Throwable ignored) {
        }
    }

    private static List<Candidate> collect() {
        LinkedHashMap<String, Candidate> out = new LinkedHashMap<>();
        String fresh = null;
        for (String source : SOURCES) {
            String text = download(source);
            if (text != null && parse(text, out) > 0) {
                fresh = text;
                break;
            }
        }
        if (fresh != null) {
            try {
                store().edit().putString("cache", fresh).apply();
            } catch (Throwable ignored) {
            }
        } else {
            try {
                parse(store().getString("cache", ""), out);
            } catch (Throwable ignored) {
            }
        }
        StringBuilder builtin = new StringBuilder();
        for (String line : BUILTIN) {
            builtin.append(line).append('\n');
        }
        parse(builtin.toString(), out);
        ArrayList<Candidate> list = new ArrayList<>(out.values());
        if (list.size() > MAX_SERVERS) {
            list = new ArrayList<>(list.subList(0, MAX_SERVERS));
        }
        return list;
    }

    private static String download(String source) {
        HttpURLConnection c = null;
        try {
            c = (HttpURLConnection) new URL(source + "?t=" + (System.currentTimeMillis() / 60000)).openConnection();
            c.setConnectTimeout(7000);
            c.setReadTimeout(7000);
            c.setUseCaches(false);
            if (c.getResponseCode() != 200) {
                return null;
            }
            StringBuilder sb = new StringBuilder();
            try (BufferedReader r = new BufferedReader(new InputStreamReader(c.getInputStream(), "UTF-8"))) {
                String line;
                int count = 0;
                while ((line = r.readLine()) != null && count++ < 500) {
                    sb.append(line).append('\n');
                }
            }
            return sb.toString();
        } catch (Throwable t) {
            return null;
        } finally {
            if (c != null) {
                c.disconnect();
            }
        }
    }

    private static int parse(String text, LinkedHashMap<String, Candidate> out) {
        if (text == null) {
            return 0;
        }
        int n = 0;
        for (String raw : text.split("\n")) {
            String line = raw.trim();
            if (line.length() == 0 || line.startsWith("#") || line.length() > 800 || !line.contains("server=")) {
                continue;
            }
            try {
                ProxySettings s = ProxySettings.fromUri(Uri.parse(line));
                if (s == null || !s.isValid()) {
                    continue;
                }
                if (s.getType() != ProxySettings.Type.WEB && (s.getPort() <= 0 || s.getPort() > 65535)) {
                    continue;
                }
                String k = key(s);
                if (!out.containsKey(k)) {
                    out.put(k, new Candidate(s));
                    n++;
                }
            } catch (Throwable ignored) {
            }
        }
        return n;
    }

    private static void verify(final List<Candidate> list, final Listener listener) {
        final boolean[] finished = {false};
        final int[] left = {list.size()};
        final Runnable end = new Runnable() {
            @Override
            public void run() {
                if (!finished[0]) {
                    finished[0] = true;
                    finish(list, listener);
                }
            }
        };
        AndroidUtilities.runOnUIThread(end, CHECK_TIMEOUT_MS);
        for (final Candidate c : list) {
            try {
                ConnectionsManager.getInstance(UserConfig.selectedAccount).checkProxy(c.settings, new RequestTimeDelegate() {
                    @Override
                    public void run(final long time) {
                        AndroidUtilities.runOnUIThread(new Runnable() {
                            @Override
                            public void run() {
                                if (finished[0]) {
                                    return;
                                }
                                c.real = time;
                                if (--left[0] == 0) {
                                    AndroidUtilities.cancelRunOnUIThread(end);
                                    end.run();
                                }
                            }
                        });
                    }
                });
            } catch (Throwable t) {
                if (--left[0] == 0) {
                    AndroidUtilities.cancelRunOnUIThread(end);
                    end.run();
                }
            }
        }
    }

    private static void finish(List<Candidate> list, Listener listener) {
        busy = false;
        List<Candidate> good = new ArrayList<>();
        for (Candidate c : list) {
            if (c.real >= 0) {
                good.add(c);
            }
        }
        if (good.isEmpty()) {
            listener.done(0, -1, true);
            return;
        }
        Collections.sort(good, new Comparator<Candidate>() {
            @Override
            public int compare(Candidate a, Candidate b) {
                return Long.compare(a.real, b.real);
            }
        });
        if (good.size() > KEEP) {
            good = new ArrayList<>(good.subList(0, KEEP));
        }
        try {
            apply(good);
            store().edit().putLong("ping", good.get(0).real).apply();
            listener.done(good.size(), good.get(0).real, true);
        } catch (Throwable t) {
            listener.done(0, -1, true);
        }
    }

    private static void apply(List<Candidate> good) {
        SharedConfig.loadProxyList();
        // убираем серверы, которые VPN добавил в прошлый раз, чтобы список не разрастался
        HashSet<String> old = added();
        for (SharedConfig.ProxyInfo info : new ArrayList<>(SharedConfig.proxyList)) {
            if (info != null && info.settings != null && old.contains(key(info.settings))) {
                SharedConfig.deleteProxy(info);
            }
        }
        JSONArray mine = new JSONArray();
        SharedConfig.ProxyInfo best = null;
        for (int i = good.size() - 1; i >= 0; i--) {
            ProxySettings s = good.get(i).settings;
            SharedConfig.ProxyInfo kept = SharedConfig.addProxy(new SharedConfig.ProxyInfo(s));
            mine.put(key(s));
            best = kept;
        }
        store().edit().putString("added", mine.toString()).apply();
        SharedConfig.currentProxy = best;
        SharedPreferences.Editor editor = MessagesController.getGlobalMainSettings().edit();
        best.settings.toSharedPreferences(editor);
        editor.putBoolean("proxy_enabled", true);
        editor.putBoolean("proxy_rotation", good.size() > 1);
        editor.putInt("proxy_rotation_timeout", 10);
        editor.commit();
        // если сервер перестанет отвечать, Telegram сам переключится на следующий
        SharedConfig.proxyRotationEnabled = good.size() > 1;
        SharedConfig.saveConfig();
        ConnectionsManager.setProxySettings(true, best.settings);
        NotificationCenter.getGlobalInstance().postNotificationName(NotificationCenter.proxySettingsChanged);
    }
}
