package org.telegram.ui;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.SystemClock;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;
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
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

/**
 * Telegyou VPN: собственные серверы Telegyou одной кнопкой.
 *
 * Серверы перечислены в файле vpn/servers.txt в репозитории (ссылки вида
 * https://t.me/proxy?server=...&port=443&secret=ee...). Мод скачивает свежий список,
 * проверяет каждый сервер настоящим подключением Telegram, включает самые быстрые
 * и оставляет автосмену, если какой-то сервер перестанет отвечать.
 * Если список не скачался, берётся последний удачный или встроенный при сборке.
 *
 * Умный бесплатный режим: если своих серверов нет или ни один не ответил, VPN сам
 * проверяет открытый список бесплатных MTProto-прокси и включает 5 самых быстрых.
 * Автовключение: если Telegram долго не может подключиться, VPN включается сам.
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

    /** Открытые списки бесплатных MTProto-прокси (чужие серверы, запасной вариант). */
    private static final String[] FREE_SOURCES = {
            "https://raw.githubusercontent.com/SoliSpirit/mtproto/master/all_proxies.txt",
            "https://cdn.jsdelivr.net/gh/SoliSpirit/mtproto@master/all_proxies.txt"
    };

    private static final int MAX_SERVERS = 20;
    private static final int KEEP = 5;
    private static final long CHECK_TIMEOUT_MS = 15000;
    private static final int FREE_SAMPLE = 120;
    private static final int FREE_CHECKS = 24;

    public static final String MODE_OWN = "own";
    public static final String MODE_FREE = "free";

    /** Сколько Telegram должен не подключаться, чтобы VPN включился сам. */
    private static final long WATCH_STUCK_MS = 15000;
    /** Сколько ждать, если VPN уже включён, но сервер не отвечает, прежде чем искать новые. */
    private static final long WATCH_PROXY_STUCK_MS = 25000;
    /** Не чаще одной автопопытки за это время. */
    private static final long WATCH_COOLDOWN_MS = 10 * 60 * 1000;
    /** После ручного выключения VPN автовключение молчит это время. */
    private static final long WATCH_MANUAL_OFF_MS = 30 * 60 * 1000;
    private static final long WATCH_TICK_MS = 5000;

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
        long tcp = -1;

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

    /** own = свои серверы Telegyou, free = бесплатные открытые серверы. */
    public static String lastMode() {
        try {
            return store().getString("mode", MODE_OWN);
        } catch (Throwable t) {
            return MODE_OWN;
        }
    }

    /** Адрес лучшего сервера, который включил VPN. */
    public static String lastServer() {
        try {
            return store().getString("server", "");
        } catch (Throwable t) {
            return "";
        }
    }

    /** Код страны лучшего сервера (DE, NL, ...) или пустая строка. */
    public static String lastCountryCode() {
        try {
            return store().getString("country", "");
        } catch (Throwable t) {
            return "";
        }
    }

    /** Название страны сервера на языке телефона и флаг, или пустая строка. */
    public static String lastCountry() {
        String code = lastCountryCode();
        if (code.length() != 2) {
            return "";
        }
        String name = code;
        try {
            String n = new Locale("", code).getDisplayCountry();
            if (n != null && n.length() > 0) {
                name = n;
            }
        } catch (Throwable ignored) {
        }
        return flag(code) + " " + name;
    }

    private static String flag(String code) {
        try {
            String c = code.toUpperCase(Locale.ROOT);
            int a = 0x1F1E6 + (c.charAt(0) - 'A');
            int b = 0x1F1E6 + (c.charAt(1) - 'A');
            return new String(Character.toChars(a)) + new String(Character.toChars(b));
        } catch (Throwable t) {
            return "";
        }
    }

    /** Строка для карточки: «Бесплатный сервер · Германия · 120 мс». */
    public static String describe() {
        StringBuilder sb = new StringBuilder();
        sb.append(MODE_FREE.equals(lastMode()) ? "Бесплатный сервер" : "Сервер Telegyou");
        String country = lastCountry();
        if (country.length() > 0) {
            sb.append(" \u00b7 ").append(country);
        }
        long ms = lastPing();
        if (ms > 0) {
            sb.append(" \u00b7 ").append(ms).append(" мс");
        }
        return sb.toString();
    }

    public static boolean autoEnabled() {
        try {
            return store().getBoolean("auto", true);
        } catch (Throwable t) {
            return true;
        }
    }

    public static void setAutoEnabled(boolean on) {
        try {
            store().edit().putBoolean("auto", on).apply();
        } catch (Throwable ignored) {
        }
    }

    /** Подпись для быстрой кнопки в меню. */
    public static String menuLabel() {
        if (busy) {
            return "VPN: подключаюсь…";
        }
        return isOn() ? "Выключить VPN" : "Включить VPN";
    }

    /** Быстрая кнопка: включает или выключает VPN и показывает короткое сообщение. */
    public static void quickToggle() {
        if (busy) {
            toast("VPN уже подключается");
            return;
        }
        if (isOn()) {
            disable();
            toast("VPN выключен");
            return;
        }
        toast("Включаю VPN…");
        enable(new Listener() {
            @Override
            public void done(int connected, long bestMs, boolean hadServers) {
                if (connected > 0) {
                    toast("VPN включён: " + describe());
                } else {
                    toast("Не нашёл работающий сервер. Попробуй позже");
                }
            }
        });
    }

    private static void toast(String text) {
        try {
            Toast.makeText(ApplicationLoader.applicationContext, text, Toast.LENGTH_SHORT).show();
        } catch (Throwable ignored) {
        }
    }

    /** Заново измеряет пинг текущего сервера VPN и вызывает after в главном потоке. */
    public static void measure(final Runnable after) {
        try {
            if (busy || !isOn()) {
                return;
            }
            ProxySettings cur = ProxySettings.fromSharedPreferences(MessagesController.getGlobalMainSettings());
            if (cur == null || !cur.isValid()) {
                return;
            }
            ConnectionsManager.getInstance(UserConfig.selectedAccount).checkProxy(cur, new RequestTimeDelegate() {
                @Override
                public void run(final long time) {
                    AndroidUtilities.runOnUIThread(new Runnable() {
                        @Override
                        public void run() {
                            if (time > 0) {
                                try {
                                    store().edit().putLong("ping", time).apply();
                                } catch (Throwable ignored) {
                                }
                            }
                            if (after != null) {
                                after.run();
                            }
                        }
                    });
                }
            });
        } catch (Throwable ignored) {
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
                final boolean own = !all.isEmpty();
                if (!own) {
                    // своих серверов нет: умный бесплатный режим
                    try {
                        all = collectFree();
                    } catch (Throwable ignored) {
                    }
                }
                final List<Candidate> list = all;
                AndroidUtilities.runOnUIThread(new Runnable() {
                    @Override
                    public void run() {
                        if (list.isEmpty()) {
                            busy = false;
                            listener.done(0, -1, own);
                        } else {
                            verify(list, own ? MODE_OWN : MODE_FREE, listener);
                        }
                    }
                });
            }
        }, "telegyou-vpn").start();
    }

    /** Свои серверы не ответили: пробуем бесплатные. Вызывается из главного потока. */
    private static void fallbackFree(final Listener listener) {
        new Thread(new Runnable() {
            @Override
            public void run() {
                List<Candidate> all = new ArrayList<>();
                try {
                    all = collectFree();
                } catch (Throwable ignored) {
                }
                final List<Candidate> list = all;
                AndroidUtilities.runOnUIThread(new Runnable() {
                    @Override
                    public void run() {
                        if (list.isEmpty()) {
                            busy = false;
                            listener.done(0, -1, true);
                        } else {
                            verify(list, MODE_FREE, listener);
                        }
                    }
                });
            }
        }, "telegyou-vpn-free").start();
    }

    /** Выключает прокси Telegyou VPN. Серверы остаются в списке прокси Telegram. */
    public static void disable() {
        try {
            store().edit().putLong("offAt", System.currentTimeMillis()).apply();
        } catch (Throwable ignored) {
        }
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
            c = (HttpURLConnection) new URL(source + (source.indexOf('?') >= 0 ? "&t=" : "?t=") + (System.currentTimeMillis() / 60000)).openConnection();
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
                while ((line = r.readLine()) != null && count++ < 3000) {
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

    /**
     * Бесплатные открытые серверы: берём случайные 120 из списка, проверяем, открыт ли порт,
     * и отдаём на настоящую проверку 24 самых быстрых. Вызывать не из главного потока.
     */
    private static List<Candidate> collectFree() throws InterruptedException {
        LinkedHashMap<String, Candidate> out = new LinkedHashMap<>();
        for (String source : FREE_SOURCES) {
            String text = download(source);
            if (text != null && parse(text, out) > 0) {
                break;
            }
        }
        List<Candidate> all = new ArrayList<>();
        for (Candidate c : out.values()) {
            if (c.settings.getType() == ProxySettings.Type.MTPROTO) {
                all.add(c);
            }
        }
        if (all.isEmpty()) {
            return all;
        }
        Collections.shuffle(all);
        final List<Candidate> sample = new ArrayList<>(all.subList(0, Math.min(FREE_SAMPLE, all.size())));
        ExecutorService pool = Executors.newFixedThreadPool(16);
        for (final Candidate c : sample) {
            pool.execute(new Runnable() {
                @Override
                public void run() {
                    c.tcp = tcp(c.settings.getAddress(), c.settings.getPort());
                }
            });
        }
        pool.shutdown();
        pool.awaitTermination(16, TimeUnit.SECONDS);
        pool.shutdownNow();
        List<Candidate> alive = new ArrayList<>();
        for (Candidate c : sample) {
            if (c.tcp >= 0) {
                alive.add(c);
            }
        }
        Collections.sort(alive, new Comparator<Candidate>() {
            @Override
            public int compare(Candidate a, Candidate b) {
                return Long.compare(a.tcp, b.tcp);
            }
        });
        return new ArrayList<>(alive.subList(0, Math.min(FREE_CHECKS, alive.size())));
    }

    private static long tcp(String host, int port) {
        Socket s = new Socket();
        long t0 = SystemClock.elapsedRealtime();
        try {
            s.connect(new InetSocketAddress(host, port), 3000);
            return Math.max(1, SystemClock.elapsedRealtime() - t0);
        } catch (Throwable t) {
            return -1;
        } finally {
            try {
                s.close();
            } catch (Throwable ignored) {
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

    private static void verify(final List<Candidate> list, final String mode, final Listener listener) {
        final boolean[] finished = {false};
        final int[] left = {list.size()};
        final Runnable end = new Runnable() {
            @Override
            public void run() {
                if (!finished[0]) {
                    finished[0] = true;
                    finish(list, mode, listener);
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

    private static void finish(List<Candidate> list, String mode, Listener listener) {
        List<Candidate> good = new ArrayList<>();
        for (Candidate c : list) {
            if (c.real >= 0) {
                good.add(c);
            }
        }
        if (good.isEmpty()) {
            if (MODE_OWN.equals(mode)) {
                // свои серверы молчат: умный режим пробует бесплатные
                fallbackFree(listener);
                return;
            }
            busy = false;
            listener.done(0, -1, true);
            return;
        }
        busy = false;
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
            final ProxySettings best = good.get(0).settings;
            store().edit()
                    .putLong("ping", good.get(0).real)
                    .putString("mode", mode)
                    .putString("server", best.getAddress())
                    .putString("country", "")
                    .apply();
            listener.done(good.size(), good.get(0).real, true);
            lookupCountry(best.getAddress());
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

    /**
     * Узнаёт страну сервера по его IP через открытый сервис геолокации.
     * Отправляется только адрес сервера, никаких данных пользователя.
     */
    private static void lookupCountry(final String host) {
        new Thread(new Runnable() {
            @Override
            public void run() {
                String code = "";
                try {
                    String ip = InetAddress.getByName(host).getHostAddress();
                    String json = download("https://ipwho.is/" + ip + "?fields=success,country_code");
                    if (json != null) {
                        JSONObject o = new JSONObject(json.trim());
                        if (o.optBoolean("success", false)) {
                            code = o.optString("country_code", "");
                        }
                    }
                    if (code.length() != 2) {
                        String plain = download("https://ipapi.co/" + ip + "/country/");
                        code = plain == null ? "" : plain.trim();
                    }
                } catch (Throwable ignored) {
                }
                if (code.length() != 2 || !Character.isLetter(code.charAt(0)) || !Character.isLetter(code.charAt(1))) {
                    return;
                }
                final String found = code.toUpperCase(Locale.ROOT);
                AndroidUtilities.runOnUIThread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            if (!host.equals(lastServer())) {
                                return;
                            }
                            store().edit().putString("country", found).apply();
                            NotificationCenter.getGlobalInstance().postNotificationName(NotificationCenter.proxySettingsChanged);
                        } catch (Throwable ignored) {
                        }
                    }
                });
            }
        }, "telegyou-vpn-geo").start();
    }

    // ---------- автовключение ----------

    private static boolean watching;
    private static long stuckSince;
    private static long proxyStuckSince;
    private static long lastAuto;

    /** Запускает присмотр за связью. Вызывается при каждом открытии приложения, повторный вызов ничего не делает. */
    public static void startWatch() {
        if (watching) {
            return;
        }
        watching = true;
        AndroidUtilities.runOnUIThread(WATCH, WATCH_TICK_MS);
    }

    private static final Runnable WATCH = new Runnable() {
        @Override
        public void run() {
            if (ApplicationLoader.mainInterfacePaused) {
                // приложение свёрнуто: не следим, при возвращении startWatch() запустит заново
                watching = false;
                stuckSince = 0;
                proxyStuckSince = 0;
                return;
            }
            try {
                tick();
            } catch (Throwable ignored) {
            }
            AndroidUtilities.runOnUIThread(this, WATCH_TICK_MS);
        }
    };

    private static void tick() {
        long now = SystemClock.elapsedRealtime();
        if (!autoEnabled() || busy || !ApplicationLoader.isNetworkOnline()) {
            stuckSince = 0;
            proxyStuckSince = 0;
            return;
        }
        int state = ConnectionsManager.getInstance(UserConfig.selectedAccount).getConnectionState();
        boolean proxyOn = MessagesController.getGlobalMainSettings().getBoolean("proxy_enabled", false);
        boolean coolingDown = lastAuto != 0 && now - lastAuto < WATCH_COOLDOWN_MS;

        // 1) Telegram без прокси долго не может подключиться: включаем VPN
        if (!proxyOn && state == ConnectionsManager.ConnectionStateConnecting) {
            if (stuckSince == 0) {
                stuckSince = now;
            }
            long offAt = store().getLong("offAt", 0);
            boolean manualOff = offAt != 0 && System.currentTimeMillis() - offAt < WATCH_MANUAL_OFF_MS;
            if (now - stuckSince >= WATCH_STUCK_MS && !coolingDown && !manualOff) {
                stuckSince = 0;
                lastAuto = now;
                enable(new Listener() {
                    @Override
                    public void done(int connected, long bestMs, boolean hadServers) {
                        if (connected > 0) {
                            toast("Telegram не мог подключиться, VPN включён сам");
                        }
                    }
                });
            }
        } else {
            stuckSince = 0;
        }

        // 2) VPN включён, но ни один сервер не отвечает: подбираем новые
        if (proxyOn && isOn() && state == ConnectionsManager.ConnectionStateConnectingToProxy) {
            if (proxyStuckSince == 0) {
                proxyStuckSince = now;
            }
            if (now - proxyStuckSince >= WATCH_PROXY_STUCK_MS && !coolingDown) {
                proxyStuckSince = 0;
                lastAuto = now;
                enable(new Listener() {
                    @Override
                    public void done(int connected, long bestMs, boolean hadServers) {
                        if (connected > 0) {
                            toast("Серверы VPN перестали отвечать, подобрал новые");
                        }
                    }
                });
            }
        } else {
            proxyStuckSince = 0;
        }
    }
}
