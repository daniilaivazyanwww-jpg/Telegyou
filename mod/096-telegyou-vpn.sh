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
s = open(FRAG, encoding="utf-8").read()
if "telegyou:vpn" in s:
    print("vpn: карточка уже есть")
else:
    anchor_build = "    @Override\n    protected void build(final Context c, LinearLayout list) {\n"
    anchor_status = "        add(list, status, 4);\n        refreshStatus();\n"
    if s.count(anchor_build) != 1 or s.count(anchor_status) != 1:
        print("WARNING vpn: место на странице «Прокси» не найдено, VPN не добавлен")
        raise SystemExit(0)
    has_free = "private void askFree()" in s
    offer_free = """        try {
            org.telegram.ui.ActionBar.AlertDialog.Builder b = new org.telegram.ui.ActionBar.AlertDialog.Builder(getParentActivity());
            b.setTitle("Telegyou VPN");
            b.setMessage("Свои серверы Telegyou пока не подключены. Можно включить бесплатные открытые серверы, они чужие и работают медленнее.");
            b.setPositiveButton("Бесплатные серверы", new org.telegram.ui.ActionBar.AlertDialog.OnButtonClickListener() {
                @Override
                public void onClick(org.telegram.ui.ActionBar.AlertDialog dialog, int which) {
                    findFree();
                }
            });
            b.setNegativeButton("Отмена", null);
            showDialog(b.create());
        } catch (Throwable ignored) {
        }
""" if has_free else """        toast("Свои серверы Telegyou пока не подключены");
"""
    methods = """    private TextView vpnTitle;
    private TextView vpnInfo;
    private TextView vpnButton;

    private void refreshVpn() {
        try {
            if (vpnTitle == null || vpnInfo == null || vpnButton == null) {
                return;
            }
            boolean on = TelegyouVpn.isOn();
            if (TelegyouVpn.isBusy()) {
                vpnTitle.setText("Подключаюсь…");
                vpnInfo.setText("Проверяю серверы Telegyou");
            } else if (on) {
                long ms = TelegyouVpn.lastPing();
                vpnTitle.setText("VPN включён");
                vpnInfo.setText(ms > 0 ? "Сервер Telegyou, ответ " + ms + " мс" : "Сервер Telegyou");
            } else {
                vpnTitle.setText("VPN выключен");
                vpnInfo.setText("Свои серверы Telegyou для обхода блокировок. Работает только внутри Telegyou.");
            }
            vpnButton.setText(on ? "Выключить VPN" : "Включить VPN");
        } catch (Throwable ignored) {
        }
    }

    private void offerVpnFree() {
""" + offer_free + """    }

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
                } else if (!hadServers) {
                    offerVpnFree();
                } else {
                    toast("Серверы Telegyou сейчас не отвечают. Попробуй позже");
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
        add(list, vpnButton, 12);
        refreshVpn();
"""
    s = s.replace(anchor_build, to_ascii(methods) + anchor_build, 1)
    s = s.replace(anchor_status, anchor_status + to_ascii(card), 1)
    open(FRAG, "w", encoding="utf-8").write(s)
    print("vpn: карточка Telegyou VPN добавлена на страницу «Прокси»")

# 3) Переводы
T = {
    "Подключаюсь…": ["Connecting…", "Підключаюсь…"],
    "Проверяю серверы Telegyou": ["Checking Telegyou servers", "Перевіряю сервери Telegyou"],
    "VPN включён": ["VPN is on", "VPN увімкнено"],
    "VPN выключен": ["VPN is off", "VPN вимкнено"],
    "Сервер Telegyou, ответ ": ["Telegyou server, response ", "Сервер Telegyou, відповідь "],
    " мс": [" ms", " мс"],
    "Сервер Telegyou": ["Telegyou server", "Сервер Telegyou"],
    "Свои серверы Telegyou для обхода блокировок. Работает только внутри Telegyou.":
        ["Telegyou's own servers to get around blocking. Works only inside Telegyou.",
         "Власні сервери Telegyou для обходу блокувань. Працює лише всередині Telegyou."],
    "Выключить VPN": ["Turn VPN off", "Вимкнути VPN"],
    "Включить VPN": ["Turn VPN on", "Увімкнути VPN"],
    "Свои серверы Telegyou пока не подключены. Можно включить бесплатные открытые серверы, они чужие и работают медленнее.":
        ["Telegyou's own servers are not connected yet. You can turn on free public servers instead: they belong to other people and are slower.",
         "Власні сервери Telegyou ще не підключені. Можна увімкнути безкоштовні відкриті сервери: вони чужі й працюють повільніше."],
    "Бесплатные серверы": ["Free servers", "Безкоштовні сервери"],
    "Отмена": ["Cancel", "Скасувати"],
    "Свои серверы Telegyou пока не подключены": ["Telegyou's own servers are not connected yet", "Власні сервери Telegyou ще не підключені"],
    "Серверы Telegyou сейчас не отвечают. Попробуй позже": ["Telegyou servers are not responding right now. Try later", "Сервери Telegyou зараз не відповідають. Спробуй пізніше"],
}
d = json.load(open("mod/i18n.json", encoding="utf-8"))
for k, v in T.items():
    d.setdefault(k, v)
json.dump(d, open("mod/i18n.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
PY
