#!/bin/bash
# Telegyou VPN: свои серверы Telegyou одной кнопкой на странице «Прокси».
# Серверы берутся из vpn/servers.txt (как поднять сервер: vpn/README.md).
# Модуль только добавляет новое: если нужного места нет, он пишет WARNING и ничего не трогает.
python3 - <<'PY'
import sys, json, os
sys.path.insert(0, "mod")
from _ascii import to_ascii
B = "TMessagesProj/src/main/java/org/telegram/"
FRAG = B + "ui/TelegyouProxyFragment.java"

if not os.path.exists(FRAG):
    print("WARNING vpn: TelegyouProxyFragment.java не найден (нужен 038-proxy-ui.sh), VPN не добавлен")
    raise SystemExit(0)

# 1) TelegyouVpn.java со встроенным списком серверов из vpn/servers.txt
links = []
if os.path.exists("vpn/servers.txt"):
    for raw in open("vpn/servers.txt", encoding="utf-8"):
        line = raw.strip()
        if not line or line.startswith("#") or "server=" not in line:
            continue
        if not (line.startswith("https://t.me/") or line.startswith("tg://")):
            print("WARNING vpn: пропущена строка, это не ссылка t.me или tg://")
            continue
        if any(ord(ch) < 32 or ord(ch) > 126 for ch in line):
            print("WARNING vpn: пропущена строка с недопустимыми символами")
            continue
        links.append(line)
lit = ",\n".join('            "' + l.replace("\\", "\\\\").replace('"', '\\"') + '"' for l in links)
src = open("mod/java/TelegyouVpn.java", encoding="utf-8").read()
marker = "            /*TELEGYOU_VPN_BUILTIN*/"
if src.count(marker) != 1:
    print("WARNING vpn: метка встроенного списка не найдена, VPN не добавлен")
    raise SystemExit(0)
src = src.replace(marker, lit if lit else marker, 1)
open(B + "ui/TelegyouVpn.java", "w", encoding="ascii").write(to_ascii(src))
print("vpn: TelegyouVpn.java записан, встроенных серверов:", len(links))

# 2) Карточка «Telegyou VPN» на странице «Прокси»
def add_card():
    s = open(FRAG, encoding="utf-8").read()
    if "telegyou:vpn" in s:
        print("vpn: карточка уже есть")
        return
    anchor_build = "    @Override\n    protected void build(final Context c, LinearLayout list) {\n"
    anchor_status = "        add(list, status, 4);\n        refreshStatus();\n"
    if s.count(anchor_build) != 1 or s.count(anchor_status) != 1:
        print("WARNING vpn: место на странице «Прокси» не найдено, карточка VPN не добавлена")
        return
    methods = """    private TextView vpnTitle;
    private TextView vpnInfo;
    private TextView vpnButton;
    private boolean vpnPolling;

    private final Runnable vpnRefresher = new Runnable() {
        @Override
        public void run() {
            vpnPolling = false;
            refreshVpn();
            refreshStatus();
        }
    };

    private void refreshVpn() {
        try {
            if (vpnTitle == null || vpnInfo == null || vpnButton == null) {
                return;
            }
            boolean on = TelegyouVpn.isOn();
            if (TelegyouVpn.isBusy()) {
                vpnTitle.setText("Подключаюсь…");
                vpnInfo.setText("Ищу самые быстрые серверы");
                if (!vpnPolling) {
                    vpnPolling = true;
                    org.telegram.messenger.AndroidUtilities.runOnUIThread(vpnRefresher, 1000);
                }
            } else if (on) {
                vpnTitle.setText("VPN включён");
                vpnInfo.setText(TelegyouVpn.describe());
            } else {
                vpnTitle.setText("VPN выключен");
                vpnInfo.setText("Свои серверы Telegyou, а если их нет, самые быстрые бесплатные. Работает только внутри Telegyou.");
            }
            vpnButton.setText(TelegyouVpn.isBusy() ? "Подключаюсь…" : on ? "Выключить VPN" : "Включить VPN");
        } catch (Throwable ignored) {
        }
    }

    private void toggleVpn() {
        if (TelegyouVpn.isBusy()) {
            return;
        }
        if (TelegyouVpn.isOn()) {
            TelegyouVpn.disable();
            refreshVpn();
            refreshStatus();
            toast("VPN выключен");
            return;
        }
        TelegyouVpn.enable(new TelegyouVpn.Listener() {
            @Override
            public void done(int connected, long bestMs, boolean hadServers) {
                refreshVpn();
                refreshStatus();
                if (connected > 0) {
                    toast("VPN включён");
                    // страна сервера приходит чуть позже
                    org.telegram.messenger.AndroidUtilities.runOnUIThread(vpnRefresher, 3000);
                } else {
                    toast("Не нашёл работающий сервер. Проверь интернет и попробуй ещё раз");
                }
            }
        });
        refreshVpn();
    }

"""
    card = """        add(list, TelegyouUi.section(c, "Telegyou VPN"), 18); // telegyou:vpn
        LinearLayout vpnCard = TelegyouUi.card(c);
        vpnCard.setOrientation(LinearLayout.VERTICAL);
        vpnCard.setPadding(TelegyouUi.dp(20), TelegyouUi.dp(16), TelegyouUi.dp(20), TelegyouUi.dp(16));
        vpnTitle = TelegyouUi.text(c, "", 18, Color.WHITE, true);
        vpnInfo = TelegyouUi.text(c, "", 13, 0xB3FFFFFF, false);
        vpnCard.addView(vpnTitle, TelegyouUi.matchWrap());
        LinearLayout.LayoutParams vip = TelegyouUi.matchWrap();
        vip.topMargin = TelegyouUi.dp(4);
        vpnCard.addView(vpnInfo, vip);
        add(list, vpnCard, 8);
        vpnButton = (TextView) pill(c, "Включить VPN", true, new TelegyouUi.OnClick() {
            @Override
            public void run() {
                toggleVpn();
            }
        });
        add(list, vpnButton, 8);
        LinearLayout vpnAutoCard = TelegyouUi.card(c);
        vpnAutoCard.addView(new TelegyouUi.SwitchRow(c, "Автовключение", "Если Telegram не может подключиться 15 секунд, VPN включится сам", TelegyouVpn.autoEnabled(), new TelegyouUi.OnBool() {
            @Override
            public void on(boolean v) {
                TelegyouVpn.setAutoEnabled(v);
            }
        }));
        add(list, vpnAutoCard, 12);
        refreshVpn();
        TelegyouVpn.measure(vpnRefresher);
"""
    s = s.replace(anchor_build, to_ascii(methods) + anchor_build, 1)
    s = s.replace(anchor_status, anchor_status + to_ascii(card), 1)
    open(FRAG, "w", encoding="utf-8").write(s)
    print("vpn: карточка Telegyou VPN добавлена на страницу «Прокси»")

add_card()

# 3) Автовключение: присмотр за связью запускается, когда приложение открыто
def add_watch():
    p = B + "ui/LaunchActivity.java"
    if not os.path.exists(p):
        print("WARNING vpn: LaunchActivity.java не найден, автовключение не добавлено")
        return
    s = open(p, encoding="utf-8").read()
    if "telegyou:vpnwatch" in s:
        print("vpn: автовключение уже есть")
        return
    a = "        try { org.telegram.messenger.TelegyouTheme.touch(); } catch (Throwable ignored) {}\n"
    if s.count(a) != 1:
        print("WARNING vpn: место запуска в LaunchActivity не найдено, автовключение не добавлено")
        return
    s = s.replace(a, a + "        try { org.telegram.ui.TelegyouVpn.startWatch(); } catch (Throwable ignored) {} // telegyou:vpnwatch\n", 1)
    open(p, "w", encoding="utf-8").write(s)
    print("vpn: автовключение запускается при старте")

add_watch()

# 4) Быстрая кнопка VPN в меню «⋮» на главном экране
def add_menu():
    p = B + "ui/DialogsActivity.java"
    if not os.path.exists(p):
        print("WARNING vpn: DialogsActivity.java не найден, быстрая кнопка не добавлена")
        return
    s = open(p, encoding="utf-8").read()
    if "telegyou:vpnmenu" in s:
        print("vpn: быстрая кнопка уже есть")
        return
    a = "        if (proxyMenuSubItem != null) {\n"
    if s.count(a) != 1 or "ItemOptions io = ItemOptions.makeOptions(this, optionsItem);" not in s:
        print("WARNING vpn: меню на главном экране не найдено, быстрая кнопка не добавлена")
        return
    line = "        io.add(R.drawable.outline_shield_check, org.telegram.ui.TelegyouVpn.menuLabel(), () -> org.telegram.ui.TelegyouVpn.quickToggle()); // telegyou:vpnmenu\n"
    s = s.replace(a, line + a, 1)
    open(p, "w", encoding="utf-8").write(s)
    print("vpn: быстрая кнопка VPN добавлена в меню главного экрана")

if os.path.exists("TMessagesProj/src/main/res/drawable/outline_shield_check.xml") or any(
        os.path.exists("TMessagesProj/src/main/res/" + d + "/outline_shield_check.png")
        for d in ("drawable-hdpi", "drawable-xhdpi", "drawable-xxhdpi", "drawable-mdpi")):
    add_menu()
else:
    print("WARNING vpn: значок outline_shield_check не найден, быстрая кнопка не добавлена")

# 5) Переводы
T = {
    "Подключаюсь…": ["Connecting…", "Підключаюсь…"],
    "Ищу самые быстрые серверы": ["Looking for the fastest servers", "Шукаю найшвидші сервери"],
    "VPN включён": ["VPN is on", "VPN увімкнено"],
    "VPN выключен": ["VPN is off", "VPN вимкнено"],
    " мс": [" ms", " мс"],
    "Сервер Telegyou": ["Telegyou server", "Сервер Telegyou"],
    "Бесплатный сервер": ["Free server", "Безкоштовний сервер"],
    "Свои серверы Telegyou, а если их нет, самые быстрые бесплатные. Работает только внутри Telegyou.":
        ["Telegyou's own servers, or the fastest free ones if there are none. Works only inside Telegyou.",
         "Власні сервери Telegyou, а якщо їх немає, найшвидші безкоштовні. Працює лише всередині Telegyou."],
    "Выключить VPN": ["Turn VPN off", "Вимкнути VPN"],
    "Включить VPN": ["Turn VPN on", "Увімкнути VPN"],
    "VPN: подключаюсь…": ["VPN: connecting…", "VPN: підключаюсь…"],
    "VPN уже подключается": ["VPN is already connecting", "VPN уже підключається"],
    "Включаю VPN…": ["Turning VPN on…", "Вмикаю VPN…"],
    "VPN включён: ": ["VPN is on: ", "VPN увімкнено: "],
    "Не нашёл работающий сервер. Попробуй позже": ["Couldn't find a working server. Try later", "Не знайшов робочий сервер. Спробуй пізніше"],
    "Не нашёл работающий сервер. Проверь интернет и попробуй ещё раз":
        ["Couldn't find a working server. Check your internet and try again",
         "Не знайшов робочий сервер. Перевір інтернет і спробуй ще раз"],
    "Автовключение": ["Turn on automatically", "Автоувімкнення"],
    "Если Telegram не может подключиться 15 секунд, VPN включится сам":
        ["If Telegram can't connect for 15 seconds, VPN turns on by itself",
         "Якщо Telegram не може підключитися 15 секунд, VPN увімкнеться сам"],
    "Telegram не мог подключиться, VPN включён сам": ["Telegram couldn't connect, so VPN turned on by itself", "Telegram не міг підключитися, VPN увімкнувся сам"],
    "Серверы VPN перестали отвечать, подобрал новые": ["VPN servers stopped responding, picked new ones", "Сервери VPN перестали відповідати, підібрав нові"],
}
d = json.load(open("mod/i18n.json", encoding="utf-8"))
for k, v in T.items():
    d.setdefault(k, v)
json.dump(d, open("mod/i18n.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
PY
