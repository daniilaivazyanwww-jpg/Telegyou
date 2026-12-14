#!/bin/bash
# Telegyou 1.4.2: новая страница мода внутри Telegram, связанная с настоящими настройками.
set -e
M="TMessagesProj/src/main"
mkdir -p "$M/assets/telegyou"
cat > "$M/assets/telegyou/index.html" <<'TGYHTML'
<!DOCTYPE html>
<html lang="ru">
<head>
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'">
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover" />
<title>Telegyou Mod</title>
<style>
  :root {
    --bg: #09070E;
    --card: rgba(26, 20, 40, 0.72);
    --card-border: rgba(255, 255, 255, 0.09);
    --text: #FFFFFF;
    --text-muted: rgba(255, 255, 255, 0.62);
    --accent: #A98BFF;
    --accent-rgb: 169, 139, 255;
    --dock-bg: rgba(22, 18, 32, 0.88);
    --blur: 18px;
  }

  * {
    box-sizing: border-box;
    -webkit-tap-highlight-color: transparent;
    user-select: none;
  }

  html, body {
    margin: 0;
    padding: 0;
    width: 100%;
    height: 100dvh;
    overflow: hidden;
    background: var(--bg);
    color: var(--text);
    font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Segoe UI", Roboto, sans-serif;
    transition: background 0.28s ease, color 0.25s ease;
  }

  body.light-mode {
    --bg: #F5F5F7;
    --card: #FFFFFF;
    --card-border: rgba(0, 0, 0, 0.12);
    --text: #000000;
    --text-muted: rgba(0, 0, 0, 0.72);
    --dock-bg: rgba(255, 255, 255, 0.92);
  }

  body.light-mode,
  body.light-mode * {
    color: #000000 !important;
  }

  body.light-mode .subtext,
  body.light-mode .muted {
    color: rgba(0, 0, 0, 0.72) !important;
  }

  body.light-mode .icon-badge {
    background: rgba(0, 0, 0, 0.07) !important;
    border: 1px solid rgba(0, 0, 0, 0.15) !important;
  }

  body.light-mode .icon-badge svg {
    stroke: #000000 !important;
  }

  #app {
    position: relative;
    width: 100%;
    max-width: 460px;
    height: 100dvh;
    margin: 0 auto;
    display: flex;
    flex-direction: column;
    overflow: hidden;
  }

  .scroll-area {
    flex: 1;
    overflow-y: auto;
    overflow-x: hidden;
    -webkit-overflow-scrolling: touch;
    touch-action: pan-y;
    padding: 16px 16px 140px;
    scrollbar-width: none;
  }
  .scroll-area::-webkit-scrollbar { display: none; }

  .top-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 14px;
  }

  .mini-avatar {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    overflow: hidden;
    border: 1.5px solid rgba(var(--accent-rgb), 0.5);
    display: flex;
    align-items: center;
    justify-content: center;
    background: #1B132B;
  }

  .bell-btn {
    position: relative;
    width: 42px;
    height: 42px;
    border-radius: 50%;
    background: var(--card);
    border: 1px solid var(--card-border);
    display: flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
  }

  .bell-dot {
    position: absolute;
    top: 9px;
    right: 10px;
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: var(--accent);
  }

  .update-btn {
    width: 100%;
    padding: 15px 18px;
    border-radius: 22px;
    border: none;
    background: var(--accent);
    color: #130D24;
    font-size: 16px;
    font-weight: 700;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    cursor: pointer;
    margin-bottom: 14px;
    box-shadow: 0 8px 24px rgba(var(--accent-rgb), 0.28);
  }
  body.light-mode .update-btn {
    background: #FFFFFF;
    border: 1.5px solid rgba(0, 0, 0, 0.16);
    box-shadow: 0 4px 14px rgba(0, 0, 0, 0.06);
  }

  .card {
    background: var(--card);
    border: 1px solid var(--card-border);
    border-radius: 26px;
    padding: 18px;
    margin-bottom: 12px;
  }
  body.m3e-mode {
    --bg: color-mix(in srgb, var(--accent) 5%, #110F17);
    --card: color-mix(in srgb, var(--accent) 14%, #171420);
    --card-border: transparent;
    --text: #F2EFF7;
    --text-muted: #C7C2D0;
    --dock-bg: color-mix(in srgb, var(--accent) 20%, #191624);
  }
  body.m3e-mode.m3e-light {
    --bg: color-mix(in srgb, var(--accent) 13%, #ECE6F7);
    --card: #FCFBFF;
    --card-border: transparent;
    --text: #1D1B20;
    --text-muted: #565064;
    --dock-bg: color-mix(in srgb, var(--accent) 14%, #F3EEFC);
  }
  body.m3e-mode .card,
  body.m3e-mode .tile-card,
  body.m3e-mode .swipe-fg,
  body.m3e-mode .row-card,
  body.m3e-mode .mark-row {
    background: var(--card);
    border-color: transparent;
    border-radius: 24px;
    box-shadow: none;
  }
  body.m3e-mode .hero-card {
    background: color-mix(in srgb, var(--accent) 22%, var(--card));
  }
  body.m3e-mode .icon-badge {
    background: color-mix(in srgb, var(--accent) 20%, var(--card));
    border-color: transparent;
    border-radius: 16px;
    color: var(--accent);
  }
  body.m3e-mode .dev-input {
    background: var(--card);
    color: var(--text);
    border: none;
    border-radius: 999px;
    padding: 14px 18px;
  }
  body.m3e-mode .swatch-btn {
    background: var(--card);
    color: var(--text);
    border-color: transparent;
    border-radius: 999px;
  }
  body.m3e-mode .swatch-btn.active {
    background: color-mix(in srgb, var(--accent) 24%, var(--card));
    color: var(--text);
    font-weight: 700;
  }
  body.m3e-mode .go-btn,
  body.m3e-mode .update-btn {
    border-radius: 999px;
    background: var(--accent);
    color: #FFFFFF;
    border: none;
  }
  body.m3e-mode #nav-glass-pill {
    background: color-mix(in srgb, var(--accent) 24%, var(--card));
    border-color: transparent;
    box-shadow: none;
    transition: transform 0.34s cubic-bezier(0.34, 1.56, 0.64, 1);
  }
  body.m3e-mode .switch {
    width: 52px;
    height: 32px;
    background: color-mix(in srgb, var(--accent) 10%, var(--bg));
    border: 2px solid #79747E;
  }
  body.m3e-mode .switch.on {
    background: var(--accent);
    border-color: var(--accent);
  }
  body.m3e-mode .switch::after {
    content: "";
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 14px;
    font-weight: 900;
    top: 6px;
    left: 6px;
    width: 16px;
    height: 16px;
    background: #79747E;
    color: transparent;
    transition: all 0.22s cubic-bezier(0.2, 0.9, 0.3, 1.2);
  }
  body.m3e-mode .switch.on::after {
    content: "✓";
    top: 2px;
    left: 2px;
    width: 24px;
    height: 24px;
    transform: translateX(20px);
    background: #FFFFFF;
    color: var(--accent);
  }

  .hero-card {
    text-align: center;
    padding: 26px 18px 22px;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.18) 0%, var(--card) 100%);
  }
  body.light-mode .hero-card {
    background: #FFFFFF;
  }

  .hero-avatar {
    width: 104px;
    height: 104px;
    border-radius: 50%;
    margin: 0 auto 14px;
    overflow: hidden;
    box-shadow: 0 0 32px rgba(var(--accent-rgb), 0.35);
    display: flex;
    align-items: center;
    justify-content: center;
  }

  .hero-title {
    font-size: 24px;
    font-weight: 800;
    margin: 0 0 10px;
  }

  .accent-pill {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 6px 14px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.09);
    border: 1px solid var(--card-border);
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 12px;
  }
  body.light-mode .accent-pill {
    background: rgba(0, 0, 0, 0.05);
  }

  .accent-dot {
    width: 10px;
    height: 10px;
    border-radius: 50%;
    background: var(--accent);
  }

  .version-trigger {
    font-size: 13px;
    color: var(--text-muted);
    cursor: pointer;
    padding: 4px 10px;
    border-radius: 10px;
    display: inline-block;
  }

  .grid-2 {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
    margin-bottom: 12px;
  }

  .tile-card {
    background: var(--card);
    border: 1px solid var(--card-border);
    border-radius: 24px;
    padding: 16px;
    cursor: pointer;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    min-height: 124px;
  }

  .icon-badge {
    width: 38px;
    height: 38px;
    border-radius: 12px;
    background: rgba(var(--accent-rgb), 0.14);
    border: 1px solid rgba(var(--accent-rgb), 0.25);
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 14px;
  }

  .tile-title {
    font-size: 17px;
    font-weight: 700;
    margin: 0 0 4px;
  }

  .subtext {
    font-size: 13px;
    color: var(--text-muted);
    margin: 0;
  }

  .row-card {
    display: flex;
    align-items: center;
    gap: 14px;
    cursor: pointer;
  }

  .channel-card {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
  }

  .go-btn {
    padding: 10px 18px;
    border-radius: 999px;
    background: var(--accent);
    color: #130D24;
    font-weight: 700;
    font-size: 14px;
    text-decoration: none;
    white-space: nowrap;
    flex-shrink: 0;
  }
  body.light-mode .go-btn {
    background: #FFFFFF;
    border: 1.5px solid rgba(0, 0, 0, 0.2);
  }

  .switch-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
  }

  .switch {
    position: relative;
    width: 50px;
    height: 30px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.14);
    border: 1px solid var(--card-border);
    cursor: pointer;
    flex-shrink: 0;
    transition: background 0.22s;
  }
  body.light-mode .switch {
    background: rgba(0, 0, 0, 0.12);
  }
  .switch.on {
    background: var(--accent);
  }
  body.light-mode .switch.on {
    background: rgba(0, 0, 0, 0.85);
  }
  .switch::after {
    content: "";
    position: absolute;
    top: 3px;
    left: 3px;
    width: 22px;
    height: 22px;
    border-radius: 50%;
    background: #FFFFFF;
    transition: transform 0.22s;
  }
  .switch.on::after {
    transform: translateX(20px);
    background: #140E24;
  }
  body.light-mode .switch.on::after {
    background: #FFFFFF;
  }

  .avatar-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 10px;
    margin-bottom: 18px;
  }

  .avatar-item {
    position: relative;
    aspect-ratio: 1 / 1;
    border-radius: 22px;
    overflow: hidden;
    border: 2px solid transparent;
    cursor: pointer;
    background: #161024;
  }
  .avatar-item.active {
    border-color: var(--accent);
    box-shadow: 0 0 18px rgba(var(--accent-rgb), 0.45);
  }
  body.light-mode .avatar-item.active {
    border-color: #000000;
  }

  .avatar-label {
    position: absolute;
    left: 6px;
    bottom: 6px;
    padding: 3px 8px;
    border-radius: 999px;
    background: rgba(0, 0, 0, 0.62);
    color: #FFFFFF !important;
    font-size: 11px;
    font-weight: 600;
    backdrop-filter: blur(6px);
  }

  .section-label {
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--text-muted);
    margin: 16px 4px 10px;
  }

  .swatch-grid-3 {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 8px;
  }
  .swatch-grid-2 {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 8px;
  }

  .swatch-btn {
    padding: 12px 10px;
    border-radius: 16px;
    background: var(--card);
    border: 1.5px solid var(--card-border);
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
  }
  .swatch-btn.active {
    border-color: var(--accent);
    background: rgba(var(--accent-rgb), 0.16);
  }
  body.light-mode .swatch-btn {
    background: #FFFFFF !important;
  }
  body.light-mode .swatch-btn.active {
    border-color: #000000 !important;
    background: rgba(0, 0, 0, 0.06) !important;
  }

  .swatch-circle {
    width: 16px;
    height: 16px;
    border-radius: 50%;
    flex-shrink: 0;
  }

  .deleted-preview-box {
    border-radius: 22px;
    padding: 24px 18px;
    background: linear-gradient(135deg, rgba(var(--accent-rgb), 0.24), rgba(20, 15, 34, 0.85));
    border: 1px solid var(--card-border);
    margin-bottom: 16px;
  }
  body.light-mode .deleted-preview-box {
    background: #FFFFFF;
  }

  .msg-bubble-sample {
    display: inline-block;
    max-width: 170px;
    padding: 10px 14px;
    border-radius: 16px;
    background: rgba(25, 22, 34, 0.92);
    border: 1px solid rgba(255, 255, 255, 0.1);
    font-size: 14px;
    line-height: 1.35;
    transition: opacity 0.15s;
  }
  body.light-mode .msg-bubble-sample {
    background: #F0F0F4;
    border-color: rgba(0, 0, 0, 0.15);
  }

  .mark-row {
    display: grid;
    grid-template-columns: repeat(6, 1fr);
    gap: 6px;
  }

  .mark-pill {
    height: 44px;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.08);
    border: 1.5px solid transparent;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 12px;
    font-weight: 700;
    cursor: pointer;
  }
  body.light-mode .mark-pill {
    background: rgba(0, 0, 0, 0.06);
  }
  .mark-pill.active {
    background: var(--accent);
    color: #130D24;
  }
  body.light-mode .mark-pill.active {
    background: #FFFFFF;
    border-color: #000000;
  }

  .swipe-wrap {
    position: relative;
    overflow: hidden;
    border-radius: 22px;
    margin-bottom: 10px;
  }
  .swipe-bg {
    position: absolute;
    inset: 0;
    background: #E53935;
    display: flex;
    align-items: center;
    justify-content: flex-end;
    padding-right: 20px;
    color: #FFFFFF !important;
    font-weight: 700;
    font-size: 13px;
  }
  .swipe-fg {
    position: relative;
    background: var(--card);
    border: 1px solid var(--card-border);
    border-radius: 22px;
    padding: 14px 16px;
    transition: transform 0.2s ease;
    touch-action: pan-y;
  }

  #bottom-dock {
    position: fixed;
    left: 50%;
    bottom: 10px;
    transform: translateX(-50%);
    width: calc(100% - 24px);
    max-width: 436px;
    z-index: 40;
  }

  .drag-hint {
    text-align: center;
    font-size: 11px;
    color: var(--text-muted);
    margin-bottom: 6px;
  }

  .dock-bar {
    position: relative;
    height: 68px;
    border-radius: 34px;
    background: var(--dock-bg);
    border: 1px solid rgba(255, 255, 255, 0.14);
    backdrop-filter: blur(22px);
    -webkit-backdrop-filter: blur(22px);
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    padding: 5px;
    box-shadow: 0 12px 32px rgba(0, 0, 0, 0.45);
  }
  body.light-mode .dock-bar {
    border-color: rgba(0, 0, 0, 0.16);
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.1);
  }

  #nav-glass-pill {
    position: absolute;
    top: 5px;
    left: 5px;
    width: calc(25% - 2.5px);
    height: 56px;
    border-radius: 28px;
    background: linear-gradient(135deg, rgba(var(--accent-rgb), 0.34), rgba(var(--accent-rgb), 0.12));
    border: 1.5px solid rgba(var(--accent-rgb), 0.65);
    box-shadow: 0 4px 18px rgba(var(--accent-rgb), 0.32), inset 0 1px 1px rgba(255, 255, 255, 0.35);
    transition: transform 0.26s cubic-bezier(0.22, 1, 0.36, 1);
    pointer-events: auto;
    cursor: grab;
    touch-action: none;
  }
  body.light-mode #nav-glass-pill {
    background: rgba(0, 0, 0, 0.08);
    border: 1.5px solid rgba(0, 0, 0, 0.45);
    box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
  }

  .nav-btn {
    position: relative;
    z-index: 2;
    background: none;
    border: none;
    color: var(--text-muted);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 4px;
    font-size: 11px;
    font-weight: 600;
    cursor: pointer;
  }
  .nav-btn.active {
    color: var(--text);
  }

  .modal-backdrop {
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.68);
    backdrop-filter: blur(8px);
    z-index: 90;
    display: none;
    align-items: center;
    justify-content: center;
    padding: 18px;
  }
  .modal-backdrop.open { display: flex; }

  .modal-box {
    width: 100%;
    max-width: 390px;
    background: #171224;
    border: 1px solid rgba(255, 255, 255, 0.14);
    border-radius: 26px;
    padding: 20px;
  }
  body.light-mode .modal-box {
    background: #FFFFFF;
    border-color: rgba(0, 0, 0, 0.18);
  }

  .dev-input {
    width: 100%;
    padding: 13px 14px;
    border-radius: 14px;
    border: 1px solid var(--card-border);
    background: rgba(255, 255, 255, 0.07);
    color: var(--text);
    font-size: 15px;
    margin: 12px 0;
    outline: none;
  }
  body.light-mode .dev-input {
    background: #F4F4F6;
  }

  .toast {
    position: fixed;
    top: 16px;
    left: 50%;
    transform: translateX(-50%) translateY(-80px);
    background: #1E1730;
    border: 1px solid rgba(var(--accent-rgb), 0.5);
    padding: 10px 18px;
    border-radius: 999px;
    font-size: 13px;
    font-weight: 600;
    z-index: 120;
    transition: transform 0.25s ease;
    white-space: nowrap;
  }
  body.light-mode .toast {
    background: #FFFFFF;
    border-color: #000000;
  }
  .toast.show { transform: translateX(-50%) translateY(0); }
</style>
</head>
<body>
<div id="app">
  <div id="toast" class="toast"></div>
  <div id="screen" class="scroll-area"></div>

  <div id="bottom-dock">
    <div class="drag-hint">Тяни пузырь ↔</div>
    <div class="dock-bar" id="dock-bar">
      <div id="nav-glass-pill"></div>
      <button class="nav-btn active" data-tab="0" onclick="switchTab(0)">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 10.5L12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1v-9.5z"/></svg>
        <span>Главная</span>
      </button>
      <button class="nav-btn" data-tab="1" onclick="switchTab(1)">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/><path d="M10 11v6M14 11v6"/></svg>
        <span>Удалённые</span>
      </button>
      <button class="nav-btn" data-tab="2" onclick="switchTab(2)">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><circle cx="9" cy="10" r="1"/><circle cx="15" cy="10" r="1"/><circle cx="12" cy="15" r="1"/></svg>
        <span>Внешний вид</span>
      </button>
      <button class="nav-btn" data-tab="3" onclick="switchTab(3)">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="4" rx="1"/><path d="M5 8v11a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8"/><path d="M12 12v5M9.5 14.5h5"/></svg>
        <span>Архив</span>
      </button>
    </div>
  </div>
</div>

<div id="notif-modal" class="modal-backdrop" onclick="if(event.target===this)closeModal('notif-modal')">
  <div class="modal-box">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;">
      <span style="font-weight:800;font-size:14px;letter-spacing:0.05em;">УВЕДОМЛЕНИЯ</span>
      <button class="swatch-btn" style="padding:5px 10px;font-size:12px;" onclick="clearAllNotifs()">Прочитать всё</button>
    </div>
    <div id="notif-list"></div>
  </div>
</div>

<script>
const AVATARS = [
  { id: 'classic', name: 'Классика', bg: 'linear-gradient(135deg,#C49BFF,#966BFF)', plane: '#170E29' },
  { id: 'gloss', name: 'Глянец', bg: 'linear-gradient(135deg,#8E44FF,#5A18D9)', plane: '#B892FF' },
  { id: 'glass', name: 'Стекло', bg: 'linear-gradient(135deg,#6D5DFC,#D988A1)', plane: 'rgba(255,255,255,0.65)' },
  { id: 'fluffy', name: 'Пушистая', bg: 'radial-gradient(circle,#9D5CFF,#5C23C9)', plane: '#D6B8FF' },
  { id: 'neon_line', name: 'Неон контур', bg: '#150B28', plane: '#120822', stroke: '#B87BFF' },
  { id: 'winter', name: 'Зима', bg: 'linear-gradient(180deg,#C9A8FF,#9D72F5)', plane: '#261742', snow: true },
  { id: 'neon_dark', name: 'Неон тьма', bg: 'linear-gradient(135deg,#250E4A,#090412)', plane: '#0A0514', stroke: '#9B4DFF' },
  { id: 'spring', name: 'Весна', bg: 'linear-gradient(135deg,#B788FF,#8CD9A8)', plane: '#190F2C', spring: true },
  { id: 'white', name: 'Белая', bg: 'linear-gradient(135deg,#7B3FE4,#5B21B6)', plane: '#FFFFFF' },
  { id: 'neon_black', name: 'Неон чёрный', bg: '#07060A', plane: 'transparent', stroke: '#A855F7' }
];

const COLORS = [
  { id: 'uv', name: 'Ультрафиолет', hex: '#A98BFF', rgb: '169, 139, 255' },
  { id: 'mint', name: 'Мята', hex: '#2DD4BF', rgb: '45, 212, 191' },
  { id: 'ocean', name: 'Океан', hex: '#38BDF8', rgb: '56, 189, 248' },
  { id: 'sunset', name: 'Закат', hex: '#FB923C', rgb: '251, 146, 60' },
  { id: 'lime', name: 'Лайм', hex: '#A3E635', rgb: '163, 230, 53' },
  { id: 'rose', name: 'Роза', hex: '#FB7185', rgb: '251, 113, 133' },
  { id: 'gold', name: 'Золото', hex: '#FACC15', rgb: '250, 204, 21' },
  { id: 'graphite', name: 'Графит', hex: '#94A3B8', rgb: '148, 163, 184' },
  { id: 'white', name: 'Белый', hex: '#FFFFFF', rgb: '255, 255, 255', light: true }
];

const BACKGROUNDS = [
  { id: 'dark', name: 'Тёмный', bg: '#09070E' },
  { id: 'light', name: 'Светлый', bg: '#F5F5F7', light: true },
  { id: 'midnight', name: 'Полночь', bg: '#0A1026' },
  { id: 'forest', name: 'Лес', bg: '#081C15' },
  { id: 'ocean_bg', name: 'Океан', bg: '#071E26' },
  { id: 'sunset_bg', name: 'Закат', bg: '#241109' },
  { id: 'neon_bg', name: 'Неон', bg: '#140826' },
  { id: 'glass_bg', name: 'Стекло', bg: '#110D1D' }
];

const MARKS = [
  { id: 'off', label: 'Выкл', icon: 'Выкл' },
  { id: 'trash', label: 'Корзина', icon: '🗑️' },
  { id: 'cross', label: 'Крестик', icon: '❌' },
  { id: 'ghost', label: 'Призрак', icon: '👻' },
  { id: 'ban', label: 'Запрет', icon: '🚫' },
  { id: 'stop', label: 'Кирпич', icon: '⛔' }
];

const DEFAULT_NOTIFS = [];

let state = {
  tab: 0,
  subView: null,
  avatar: 'classic',
  color: 'uv',
  bg: 'dark',
  antiDelete: true,
  markDeleted: true,
  burnMsg: true,
  savePhoto: true,
  saveVoice: true,
  saveVideo: true,
  ghostMode: true,
  hideRead: true,
  hideOnline: true,
  readNoOpen: true,
  deletedMark: 'off',
  deletedOpacity: 100,
  archiveCat: 'Все',
  archiveQuery: '',
  archiveItems: [],
  notifs: [...DEFAULT_NOTIFS]
};

try {
  const saved = JSON.parse(localStorage.getItem('tgy_state_v6'));
  if (saved) state = { ...state, ...saved };
} catch (_) {}

function saveState() {
  try { localStorage.setItem('tgy_state_v6', JSON.stringify(state)); } catch (_) {}
}

const NATIVE = window.TgyNative || null;
const GHOST = ['no_online', 'no_typing', 'no_read', 'no_stories'];
const BG_NATIVE = { dark: 0, glass_bg: 1, midnight: 2, forest: 4, neon_bg: 5, ocean_bg: 6, sunset_bg: 7 };
let blockedTotal = 0;

function esc(v) {
  return String(v == null ? '' : v).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
}

function T(s) {
  try {
    return (NATIVE && NATIVE.t) ? NATIVE.t(s) : s;
  } catch (_) {
    return s;
  }
}

function nativeOpen(page) { if (NATIVE) NATIVE.open(page); else showToast(T('Доступно внутри Telegram')); }

function syncFromNative() {
  if (!NATIVE) return;
  try {
    const s = JSON.parse(NATIVE.load());
    ['keep_deleted', 'keep_burn', ...GHOST].forEach(k => state[k] = s[k]);
    state.ghostMode = GHOST.some(k => s[k]);
    state.deletedMark = (MARKS[s.label] || { id: 'other' }).id;
    state.deletedOpacity = s.dim;
    if (COLORS[s.accent]) state.color = COLORS[s.accent].id;
    if (state.bg !== 'light' && BG_NATIVE[state.bg] !== s.bg) {
      state.bg = Object.keys(BG_NATIVE).find(k => BG_NATIVE[k] === s.bg) || 'dark';
    }
    blockedTotal = s.blocked;
    state.archiveItems = s.archive;
    state.m3e = Boolean(s.m3e);
    state.m3eDark = Boolean(s.m3e_dark);
    state.m3eAccent = s.m3e_accent || '';
    state.m3eAccentRgb = s.m3e_accent_rgb || '';
    state.show_seconds = Boolean(s.show_seconds);
    state.archive_notify = Boolean(s.archive_notify);
    document.body.classList.toggle('m3e-mode', !!state.m3e);
    document.body.classList.toggle('m3e-light', !!state.m3e && !state.m3eDark);
  } catch (_) {}
}

function toggleSeconds() {
  state.show_seconds = !state.show_seconds;
  if (NATIVE && NATIVE.setShowSeconds) NATIVE.setShowSeconds(state.show_seconds);
  saveState();
  render();
}

function toggleArchiveNotify() {
  state.archive_notify = !state.archive_notify;
  if (NATIVE && NATIVE.setArchiveNotify) NATIVE.setArchiveNotify(state.archive_notify);
  saveState();
  render();
}

function setFlag(k, v) { state[k] = v; if (NATIVE) NATIVE.setFlag(k, v); }

function setMark(id) {
  state.deletedMark = id;
  if (NATIVE) NATIVE.setLabel(MARKS.findIndex(m => m.id === id));
  saveState(); render();
}

function setDim(v) { state.deletedOpacity = v; if (NATIVE) NATIVE.setDim(v); saveState(); render(); }

function setColor(id) {
  state.color = id;
  if (NATIVE) NATIVE.setAccent(COLORS.findIndex(c => c.id === id));
  saveState(); render();
}

function setBg(id) {
  state.bg = id;
  if (NATIVE && id in BG_NATIVE) NATIVE.setBg(BG_NATIVE[id]);
  saveState(); render();
}

function refreshFromNative() { syncFromNative(); render(); }

function showToast(msg) {
  const el = document.getElementById('toast');
  el.textContent = msg;
  el.classList.add('show');
  clearTimeout(window._toastTimer);
  window._toastTimer = setTimeout(() => el.classList.remove('show'), 2200);
}

function renderAvatarSVG(avId, size = 104) {
  const av = AVATARS.find(a => a.id === avId) || AVATARS[0];
  const strokeAttr = av.stroke ? `stroke="${av.stroke}" stroke-width="5"` : '';
  const snowOverlay = av.snow ? `<circle cx="24" cy="24" r="3" fill="#fff" opacity="0.8"/><circle cx="78" cy="30" r="2.5" fill="#fff" opacity="0.8"/><path d="M10 86 Q50 76 90 88 L90 100 L10 100 Z" fill="#fff" opacity="0.85"/>` : '';
  const springOverlay = av.spring ? `<circle cx="26" cy="32" r="4" fill="#9AE6B4"/><circle cx="74" cy="70" r="4" fill="#9AE6B4"/>` : '';
  return `
    <div style="width:${size}px;height:${size}px;background:${av.bg};display:flex;align-items:center;justify-content:center;position:relative;">
      <svg width="${Math.round(size * 0.68)}" height="${Math.round(size * 0.68)}" viewBox="0 0 100 100">
        <path d="M84 22 C87 24 86 30 82 34 L70 76 C68 82 61 84 56 79 L41 65 L31 74 C29 76 26 74 26 71 L27 56 L67 32 L22 50 L12 45 C8 43 8 37 13 35 L78 20 C81 19 83 20 84 22 Z"
              fill="${av.plane}" ${strokeAttr} stroke-linejoin="round"/>
        ${snowOverlay}
        ${springOverlay}
      </svg>
    </div>
  `;
}

function applyTheme() {
  const col = COLORS.find(c => c.id === state.color) || COLORS[0];
  const bgObj = BACKGROUNDS.find(b => b.id === state.bg) || BACKGROUNDS[0];
  document.body.classList.toggle('m3e-mode', !!state.m3e);
  document.body.classList.toggle('m3e-light', !!state.m3e && !state.m3eDark);
  if (state.m3e) {
    document.body.classList.remove('light-mode');
    document.documentElement.style.setProperty('--accent', state.m3eAccent || col.hex);
    document.documentElement.style.setProperty('--accent-rgb', state.m3eAccentRgb || col.rgb);
    document.documentElement.style.removeProperty('--bg');
    return;
  }
  const isLight = Boolean(col.light || bgObj.light);

  document.body.classList.toggle('light-mode', isLight);
  document.documentElement.style.setProperty('--accent', col.hex);
  document.documentElement.style.setProperty('--accent-rgb', col.rgb);
  if (!isLight) {
    document.documentElement.style.setProperty('--bg', bgObj.bg);
  } else {
    document.documentElement.style.removeProperty('--bg');
  }
}

let verClicks = 0;
let verTimer = null;
function handleVersionTap() {
  verClicks++;
  clearTimeout(verTimer);
  verTimer = setTimeout(() => { verClicks = 0; }, 1600);
  if (verClicks >= 5) { verClicks = 0; nativeOpen('admin'); }
}

function closeModal(id) {
  document.getElementById(id).classList.remove('open');
}

function openNotifications() {
  renderNotifs();
  document.getElementById('notif-modal').classList.add('open');
}

function renderNotifs() {
  const box = document.getElementById('notif-list');
  if (!state.notifs.length) {
    box.innerHTML = `<p class="subtext" style="text-align:center;padding:18px 0;">Нет новых уведомлений</p>`;
    return;
  }
  box.innerHTML = state.notifs.map(n => `
    <div class="swipe-wrap" data-notif-id="${n.id}">
      <div class="swipe-bg">Удалить</div>
      <div class="swipe-fg">
        <div style="font-weight:700;font-size:14px;margin-bottom:4px;">${n.title}</div>
        <div class="subtext">${n.body}</div>
      </div>
    </div>
  `).join('');
  attachSwipeHandlers('#notif-list .swipe-fg', (el) => {
    const id = Number(el.parentElement.dataset.notifId);
    state.notifs = state.notifs.filter(x => x.id !== id);
    saveState();
    renderNotifs();
  });
}

function clearAllNotifs() {
  state.notifs = [];
  saveState();
  renderNotifs();
}

function attachSwipeHandlers(selector, onRemove) {
  document.querySelectorAll(selector).forEach(card => {
    let startX = 0, currentX = 0, dragging = false;
    card.addEventListener('pointerdown', (e) => {
      startX = e.clientX;
      dragging = true;
      card.style.transition = 'none';
    });
    card.addEventListener('pointermove', (e) => {
      if (!dragging) return;
      const dx = e.clientX - startX;
      if (dx < 0) {
        currentX = dx;
        card.style.transform = `translateX(${dx}px)`;
      }
    });
    const endDrag = () => {
      if (!dragging) return;
      dragging = false;
      card.style.transition = 'transform 0.22s ease';
      if (currentX < -75) {
        card.style.transform = 'translateX(-110%)';
        setTimeout(() => onRemove(card), 180);
      } else {
        card.style.transform = 'translateX(0)';
      }
      currentX = 0;
    };
    card.addEventListener('pointerup', endDrag);
    card.addEventListener('pointercancel', endDrag);
  });
}

function toggleKey(key) {
  if (key === 'ghostMode') {
    const v = !state.ghostMode;
    GHOST.forEach(k => setFlag(k, v));
    state.ghostMode = v;
  } else {
    setFlag(key, !state[key]);
    state.ghostMode = GHOST.some(k => state[k]);
  }
  saveState();
  render();
}

function switchTab(idx) {
  state.tab = idx;
  state.subView = null;
  saveState();
  updateDockPill(idx);
  render();
}

function updateDockPill(idx) {
  const pill = document.getElementById('nav-glass-pill');
  if (pill) {
    pill.style.transform = `translateX(${idx * 100}%)`;
  }
  document.querySelectorAll('.nav-btn').forEach((btn, i) => {
    btn.classList.toggle('active', i === idx);
  });
}

function setupDockDrag() {
  const bar = document.getElementById('dock-bar');
  const pill = document.getElementById('nav-glass-pill');
  let dragging = false;

  const moveToPointer = (clientX) => {
    const rect = bar.getBoundingClientRect();
    const rel = Math.max(0, Math.min(1, (clientX - rect.left) / rect.width));
    const idx = Math.min(3, Math.floor(rel * 4));
    pill.style.transform = `translateX(${idx * 100}%)`;
    document.querySelectorAll('.nav-btn').forEach((b, i) => b.classList.toggle('active', i === idx));
    return idx;
  };

  pill.addEventListener('pointerdown', (e) => {
    dragging = true;
    pill.setPointerCapture(e.pointerId);
  });
  pill.addEventListener('pointermove', (e) => {
    if (!dragging) return;
    moveToPointer(e.clientX);
  });
  pill.addEventListener('pointerup', (e) => {
    if (!dragging) return;
    dragging = false;
    const idx = moveToPointer(e.clientX);
    if (idx !== state.tab) switchTab(idx);
  });
}

function render() {
  applyTheme();
  const dh = document.querySelector('.drag-hint');
  if (dh) dh.textContent = T('Тяни пузырь') + ' ↔';
  const dockNames = ['Главная', 'Удалённые', 'Внешний вид', 'Архив'];
  document.querySelectorAll('.nav-btn span').forEach((el, i) => {
    if (dockNames[i]) el.textContent = T(dockNames[i]);
  });
  const screen = document.getElementById('screen');
  const col = COLORS.find(c => c.id === state.color) || COLORS[0];

  if (state.tab === 0) {
    screen.innerHTML = `
      <div class="top-row">
        <div class="mini-avatar">${renderAvatarSVG(state.avatar, 40)}</div>
        <button class="bell-btn" onclick="openNotifications()">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>
          ${state.notifs.length ? '<span class="bell-dot"></span>' : ''}
        </button>
      </div>

      <button class="update-btn" onclick="nativeOpen('channel')">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3"><path d="M21 12a9 9 0 1 1-2.64-6.36"/><polyline points="21 3 21 9 15 9"/></svg>
        <span>${T('Проверить обновления')}</span>
      </button>

      <div class="card hero-card">
        <div class="hero-avatar">${renderAvatarSVG(state.avatar, 104)}</div>
        <h1 class="hero-title">${T('Твой Telegyou')}</h1>
        <div class="accent-pill">
          <span class="accent-dot"></span>
          <span>${T(col.name)}</span>
        </div><br/>
        <div class="version-trigger" onclick="handleVersionTap()">${T('Версия')} 1.0.0 beta • Telegyou Build</div>
      </div>

      <div class="grid-2">
        <div class="tile-card" onclick="switchTab(1)">
          <div class="icon-badge">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/></svg>
          </div>
          <div>
            <div class="tile-title">${T('Удалённые')}</div>
            <p class="subtext">${T('Всё, что стёрли')}</p>
          </div>
        </div>
        <div class="tile-card" onclick="switchTab(2)">
          <div class="icon-badge">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/></svg>
          </div>
          <div>
            <div class="tile-title">${T('Внешний вид')}</div>
            <p class="subtext">${T('Аватар и цвета')}</p>
          </div>
        </div>
      </div>

      <div class="card row-card" onclick="switchTab(3)">
        <div class="icon-badge" style="margin:0;">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="4" rx="1"/><path d="M5 8v11a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8"/></svg>
        </div>
        <div>
          <div class="tile-title">${T('Архив')}</div>
          <p class="subtext">${T('Сохранённые копии')}</p>
        </div>
      </div>

      <div class="card row-card" onclick="nativeOpen('more')">
        <div class="icon-badge" style="margin:0;">⚙️</div>
        <div><div class="tile-title">Все настройки</div><p class="subtext">Прокси, питомец, статистика</p></div>
      </div>

      <div class="card switch-row" onclick="toggleSeconds()">
        <div>
          <div class="tile-title" style="font-size:16px;">${T('Секунды везде')}</div>
          <p class="subtext">${T('Время отправки и прочтения с секундами')}</p>
        </div>
        <div class="switch ${state.show_seconds ? 'on' : ''}"></div>
      </div>

      <div class="card channel-card">
        <div style="display:flex;align-items:center;gap:12px;min-width:0;">
          <div class="mini-avatar" style="flex-shrink:0;">${renderAvatarSVG(state.avatar, 42)}</div>
          <div style="min-width:0;">
            <div class="tile-title" style="font-size:15px;">${T('Канал Telegyou')}</div>
            <p class="subtext" style="font-size:12px;">t.me/telegyoumod • ${T('новости')}</p>
          </div>
        </div>
        <a class="go-btn" href="#" onclick="nativeOpen('channel');return false;">${T('Перейти')}</a>
      </div>

      <div class="card channel-card">
        <div style="display:flex;align-items:center;gap:12px;min-width:0;">
          <div class="mini-avatar" style="flex-shrink:0;">${renderAvatarSVG(state.avatar, 42)}</div>
          <div style="min-width:0;">
            <div class="tile-title" style="font-size:15px;">${T('Чат Telegyou')}</div>
            <p class="subtext" style="font-size:12px;">t.me/+VvfmgwAyxYM4Njcy • ${T('общение')}</p>
          </div>
        </div>
        <a class="go-btn" href="#" onclick="nativeOpen('chat');return false;">${T('Перейти')}</a>
      </div>
    `;
  } else if (state.tab === 1) {
    if (state.subView === 'deletedView') {
      const mObj = MARKS.find(m => m.id === state.deletedMark) || MARKS[0];
      const markBadge = mObj.id === 'off' ? '' : `<span style="margin-right:4px;">${mObj.icon}</span>`;
      screen.innerHTML = `
        <div style="display:flex;align-items:center;gap:12px;margin-bottom:16px;">
          <button class="bell-btn" onclick="state.subView=null;render();">←</button>
          <h2 style="margin:0;font-size:22px;">Вид удалённых</h2>
        </div>

        <div class="deleted-preview-box">
          <div class="msg-bubble-sample" style="opacity:${state.deletedOpacity / 100};">
            <div>Удалённое<br/>сообщение</div>
            <div class="subtext" style="font-size:11px;margin-top:4px;">${markBadge}12:30</div>
          </div>
        </div>

        <div class="section-label">Пометка</div>
        <div class="card" style="padding:12px;">
          <div class="mark-row">
            ${MARKS.map(m => `
              <button class="mark-pill ${state.deletedMark === m.id ? 'active' : ''}"
                      onclick="setMark('${m.id}')">
                ${m.icon}
              </button>
            `).join('')}
          </div>
        </div>

        <div class="section-label">Прозрачность</div>
        <div class="card">
          <div style="display:flex;justify-content:space-between;margin-bottom:12px;font-weight:600;">
            <span>Удалённое сообщение</span>
            <span>${state.deletedOpacity}%</span>
          </div>
          <input type="range" min="10" max="100" value="${state.deletedOpacity}" style="width:100%;accent-color:var(--accent);"
                 onchange="setDim(Number(this.value))" />
        </div>
        <p class="subtext" style="padding:0 6px;line-height:1.45;">
          Выбранная пометка появляется рядом со временем у сообщений, которые собеседник удалил, а прозрачность делает их бледнее.
        </p>
      `;
      return;
    }

    if (state.subView === 'ghost') {
      screen.innerHTML = `
        <div style="display:flex;align-items:center;gap:12px;margin-bottom:16px;">
          <button class="bell-btn" onclick="state.subView=null;render();">←</button>
          <h2 style="margin:0;font-size:22px;">Режим призрака</h2>
        </div>
        ${[
          ['ghostMode', 'Режим призрака', 'Включает все функции ниже сразу'],
          ['no_online', 'Скрывать статус онлайн', 'Твой статус «в сети» не обновляется'],
          ['no_typing', 'Скрывать «печатает»', 'Собеседник не видит, что ты пишешь'],
          ['no_read', 'Не читать сообщения', 'Собеседник не увидит «прочитано»'],
          ['no_stories', 'Скрывать просмотр историй', 'Автор не узнает, что ты смотрел']
        ].map(([k, t, s]) => `
          <div class="card switch-row" onclick="toggleKey('${k}')">
            <div><div class="tile-title" style="font-size:16px;">${t}</div><p class="subtext">${s}</p></div>
            <div class="switch ${state[k] ? 'on' : ''}"></div>
          </div>
        `).join('')}
      `;
      return;
    }

    const mObj = MARKS.find(m => m.id === state.deletedMark) || MARKS[0];
    const markPrefix = mObj.id === 'off' ? '' : `${mObj.icon} `;
    screen.innerHTML = `
      <div class="card">
        <h2 style="margin:0 0 4px;font-size:22px;">Удалённые</h2>
        <p class="subtext">Ничего не теряется.</p>
      </div>

      <div class="grid-2">
        <div class="tile-card" onclick="state.subView='ghost';render();">
          <div style="font-size:28px;">👻</div>
          <div><div class="tile-title">Режим призрака</div><p class="subtext">Невидимка</p></div>
        </div>
        <div class="tile-card" onclick="state.subView='deletedView';render();">
          <div style="font-size:28px;">👁️</div>
          <div><div class="tile-title">Вид удалённых</div><p class="subtext">Как показывать</p></div>
        </div>
      </div>

      <div class="card">
        <div class="subtext" style="margin-bottom:10px;">Превью чата • сегодня</div>
        <div style="padding:10px 14px;border-radius:16px;background:rgba(255,255,255,0.06);margin-bottom:8px;max-width:85%;">
          Привет! Смотри фото, я потом удалю
        </div>
        <div style="padding:10px 14px;border-radius:16px;background:rgba(var(--accent-rgb),0.25);margin-bottom:8px;margin-left:auto;max-width:80%;text-align:right;">
          Ок, уже сохранил копию
        </div>
        <div style="padding:10px 14px;border-radius:16px;background:rgba(255,255,255,0.06);max-width:85%;opacity:${state.deletedOpacity / 100};">
          ${markPrefix}<span>Это сообщение удалено</span>
        </div>
      </div>

      ${[
        ['keep_deleted', 'Сохранять удалённые', 'Что удалит собеседник, останется у тебя'],
        ['keep_burn', 'Сгорающие не исчезают', 'Фото и голосовые можно открывать снова']
      ].map(([k, t, s]) => `
        <div class="card switch-row" onclick="toggleKey('${k}')">
          <div><div class="tile-title" style="font-size:16px;">${t}</div><p class="subtext">${s}</p></div>
          <div class="switch ${state[k] ? 'on' : ''}"></div>
        </div>
      `).join('')}
    `;
  } else if (state.tab === 2) {
    screen.innerHTML = `
      <div class="card" style="display:flex;justify-content:space-between;align-items:center;">
        <div>
          <h2 style="margin:0 0 4px;font-size:22px;">Внешний вид</h2>
          <p class="subtext">Аватар, цвет и фон — всё сразу.</p>
        </div>
        <div style="text-align:center;">
          <div class="mini-avatar" style="width:52px;height:52px;margin:0 auto 4px;">${renderAvatarSVG(state.avatar, 52)}</div>
          <span style="font-size:11px;font-weight:700;">Выбрана</span>
        </div>
      </div>

      <div class="avatar-grid">
        ${AVATARS.map(av => `
          <div class="avatar-item ${state.avatar === av.id ? 'active' : ''}"
               onclick="state.avatar='${av.id}';saveState();render();">
            ${renderAvatarSVG(av.id, 130)}
            <div class="avatar-label">${av.name}</div>
          </div>
        `).join('')}
      </div>

      <div class="section-label">ЦВЕТ</div>
      <div class="swatch-grid-3">
        ${COLORS.map(c => `
          <div class="swatch-btn ${state.color === c.id ? 'active' : ''}"
               onclick="setColor('${c.id}')">
            <span class="swatch-circle" style="background:${c.hex};border:1px solid rgba(128,128,128,0.4);"></span>
            <span>${c.name}</span>
          </div>
        `).join('')}
      </div>
      <p class="subtext" style="margin:8px 4px 14px;">Белый = весь фон станет белым.</p>

      <div class="section-label">ФОН</div>
      <div class="swatch-grid-2">
        ${BACKGROUNDS.map(b => `
          <div class="swatch-btn ${state.bg === b.id ? 'active' : ''}"
               onclick="setBg('${b.id}')">
            <span class="swatch-circle" style="background:${b.bg};border:1px solid rgba(128,128,128,0.4);"></span>
            <span>${b.name}</span>
          </div>
        `).join('')}
      </div>
    `;
  } else if (state.tab === 3) {
    const cats = ['Все', 'Удалённые', 'Изменённые', 'Чаты', 'Группы и каналы'];
    const filtered = state.archiveItems.filter(it => {
      const catOk = state.archiveCat === 'Все'
        || (state.archiveCat === 'Удалённые' && !it.edited)
        || (state.archiveCat === 'Изменённые' && !!it.edited)
        || it.cat === state.archiveCat;
      const qOk = !state.archiveQuery || it.text.toLowerCase().includes(state.archiveQuery.toLowerCase()) || it.sender.toLowerCase().includes(state.archiveQuery.toLowerCase());
      return catOk && qOk;
    });

    screen.innerHTML = `
      <div class="card" style="display:flex;justify-content:space-between;align-items:center;position:relative;">
        <div>
          <h2 style="margin:0 0 4px;font-size:22px;">${T('Архив')}</h2>
          <p class="subtext">${T('Удалённые и изменённые сообщения')}</p>
        </div>
        <button class="bell-btn" onclick="const m=document.getElementById('arch-menu');m.style.display=m.style.display==='block'?'none':'block';">•••</button>
        <div id="arch-menu" style="display:none;position:absolute;right:16px;top:64px;z-index:20;">
          <button class="swatch-btn" onclick="if(NATIVE)NATIVE.open('archive');">${T('Открыть полный архив')}</button>
        </div>
      </div>

      <div class="card switch-row" onclick="toggleArchiveNotify()">
        <div>
          <div class="tile-title" style="font-size:16px;">${T('Сообщения об удалённых и изменённых')}</div>
          <p class="subtext">${T('Уведомлять, когда собеседник удаляет или изменяет сообщение')}</p>
        </div>
        <div class="switch ${state.archive_notify ? 'on' : ''}"></div>
      </div>

      <input class="dev-input" style="margin:0 0 12px;" placeholder="🔍 ${T('Поиск в архиве...')}" value="${esc(state.archiveQuery)}"
             onchange="state.archiveQuery=this.value;render();" />

      <div style="display:flex;gap:8px;overflow-x:auto;padding-bottom:10px;scrollbar-width:none;">
        ${cats.map(c => `
          <button class="swatch-btn ${state.archiveCat === c ? 'active' : ''}" style="padding:8px 14px;border-radius:999px;white-space:nowrap;"
                  onclick="state.archiveCat='${c}';render();">${T(c)}</button>
        `).join('')}
      </div>

      <div id="archive-list">
        ${filtered.length ? filtered.map(it => `
          <div class="swipe-wrap">
            <div class="swipe-fg">
              <div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;margin-bottom:6px;gap:8px;">
                <span style="font-weight:700;">${esc(it.sender)}</span>
                <span class="subtext">${esc(it.time)} · ${T(it.edited ? 'Изменено' : 'Удалено')}</span>
              </div>
              ${it.acc_name ? `<div class="subtext" style="font-size:11px;margin-bottom:4px;">${T('Аккаунт')}: ${esc(it.acc_name)}</div>` : ''}
              <div style="font-size:14px;line-height:1.4;">${esc(it.text)}</div>
            </div>
          </div>
        `).join('') : `
          <div style="text-align:center;padding:34px 12px;">
            <p class="subtext" style="margin-bottom:12px;">${T('Ничего не найдено.')}</p>
            <button class="swatch-btn" style="margin:0 auto;" onclick="state.archiveCat='Все';state.archiveQuery='';render();">${T('Сбросить фильтры')}</button>
          </div>
        `}
      </div>
    `;
  }
}

function tgyTick() {
  try { if (window.TgyNative && window.TgyNative.vibrate) { window.TgyNative.vibrate(); } } catch (e) {}
}
document.addEventListener('click', function (e) {
  var t = e.target.closest('button, a, [onclick], .card, .row-card, .mark-row, .switch, .switch-row, .nav-btn, .tile-card, .update-btn, .go-btn, .swatch-btn, .bell-btn, .avatar-item, .channel-card, .hero-card, [role="button"]');
  if (t) { tgyTick(); }
}, true);

syncFromNative();
setupDockDrag();
updateDockPill(state.tab);
render();
</script>
</body>
</html>
TGYHTML
cat > "$M/java/org/telegram/ui/TelegyouWebFragment.java" <<'TGYJAVA'
package org.telegram.ui;

import android.annotation.SuppressLint;
import android.content.Context;
import android.graphics.Color;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import org.json.JSONArray;
import org.json.JSONObject;
import org.telegram.messenger.AndroidUtilities;
import org.telegram.messenger.GhostMode;
import org.telegram.messenger.TelegyouDeletedArchive;
import org.telegram.messenger.TelegyouLang;
import org.telegram.messenger.TelegyouStyle;
import org.telegram.messenger.TelegyouTheme;
import org.telegram.messenger.TelegyouTranslate;
import org.telegram.messenger.browser.Browser;
import org.telegram.ui.ActionBar.BaseFragment;
import org.telegram.ui.ActionBar.Theme;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** Telegyou: новая страница мода (HTML из assets), связанная с настоящими настройками. */
public class TelegyouWebFragment extends BaseFragment {

    private static final String PAGE = "file:///android_asset/telegyou/index.html";
    private static final String[] FLAGS = {"keep_deleted", "keep_burn", "no_online", "no_typing", "no_read", "no_stories"};

    private WebView web;
    private boolean loaded;

    private static int hostBgColor() {
        return org.telegram.messenger.TelegyouExpressive.design()
                ? org.telegram.messenger.TelegyouExpressive.surfaceContainerLow()
                : 0xFF09070E;
    }

    @SuppressLint({"SetJavaScriptEnabled", "AddJavascriptInterface"})
    @Override
    public View createView(Context context) {
        TelegyouTranslate.ensureTelegramLanguage(currentAccount);
        actionBar.setAddToContainer(false);
        FrameLayout root = new FrameLayout(context);
        root.setBackgroundColor(hostBgColor());
        fragmentView = root;
        web = new WebView(context);
        web.setBackgroundColor(Color.TRANSPARENT);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        web.addJavascriptInterface(new Bridge(), "TgyNative");
        web.setWebViewClient(new WebViewClient() {
            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                return true; // страница локальная, никуда не уходим
            }

            @Override
            public void onPageFinished(WebView view, String url) {
                loaded = true;
            }
        });
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT);
        lp.topMargin = AndroidUtilities.statusBarHeight;
        root.addView(web, lp);
        web.loadUrl(PAGE);
        return root;
    }

    @Override
    public void onResume() {
        super.onResume();
        if (fragmentView != null) {
            fragmentView.setBackgroundColor(hostBgColor());
        }
        if (web != null && loaded) {
            web.evaluateJavascript("refreshFromNative()", null);
        }
    }

    @Override
    public boolean isSwipeBackEnabled(android.view.MotionEvent event) {
        return false; // внутри есть перетаскивание
    }

    @Override
    public void onFragmentDestroy() {
        if (web != null) {
            ViewGroup p = (ViewGroup) web.getParent();
            if (p != null) {
                p.removeView(web);
            }
            web.destroy();
            web = null;
        }
        super.onFragmentDestroy();
    }

    private final class Bridge {
        @JavascriptInterface
        public String t(String s) {
            return TelegyouLang.t(s);
        }

        @JavascriptInterface
        public String load() {
            try {
                JSONObject o = new JSONObject();
                for (String k : FLAGS) {
                    o.put(k, GhostMode.get(k));
                }
                o.put("label", TelegyouStyle.labelStyle());
                o.put("dim", TelegyouStyle.dimPercent());
                o.put("accent", TelegyouTheme.accentIndex());
                o.put("bg", TelegyouTheme.bgIndex());
                o.put("blocked", GhostMode.blocked());
                boolean dark = Theme.isCurrentThemeDark();
                int m3Acc = org.telegram.messenger.TelegyouExpressive.m3Accent(dark);
                o.put("m3e", org.telegram.messenger.TelegyouExpressive.design());
                o.put("m3e_dark", dark);
                o.put("m3e_accent", String.format(Locale.US, "#%06X", 0xFFFFFF & m3Acc));
                o.put("m3e_accent_rgb", Color.red(m3Acc) + ", " + Color.green(m3Acc) + ", " + Color.blue(m3Acc));
                o.put("show_seconds", TelegyouTheme.showSeconds());
                o.put("archive_notify", TelegyouDeletedArchive.notifyEnabled());
                JSONArray arr = new JSONArray();
                SimpleDateFormat f = new SimpleDateFormat(TelegyouTheme.showSeconds() ? "dd.MM HH:mm:ss" : "dd.MM HH:mm", Locale.getDefault());
                for (JSONObject r : TelegyouDeletedArchive.latest(100)) {
                    JSONObject it = new JSONObject();
                    String from = r.optString("from_name");
                    String chat = r.optString("chat_name");
                    String text = r.optString("text");
                    it.put("sender", chat.length() == 0 || chat.equals(from) ? from : from + " • " + chat);
                    it.put("text", text.length() > 0 ? text : TelegyouLang.t("Медиа") + ": " + r.optString("media"));
                    it.put("time", f.format(new Date(r.optLong("deleted_at") * 1000L)));
                    it.put("cat", r.optLong("dialog") < 0 ? "Группы и каналы" : "Чаты");
                    it.put("edited", r.optInt("edited", 0) != 0);
                    it.put("acc_name", r.optString("acc_name"));
                    arr.put(it);
                }
                o.put("archive", arr);
                return o.toString();
            } catch (Throwable t) {
                return "";
            }
        }

        @JavascriptInterface
        public void setFlag(String key, boolean value) {
            for (String k : FLAGS) {
                if (k.equals(key)) {
                    GhostMode.set(k, value);
                }
            }
        }

        @JavascriptInterface
        public void setLabel(int v) {
            if (v >= 0) {
                TelegyouStyle.setLabelStyle(v);
            }
        }

        @JavascriptInterface
        public void setDim(int v) {
            TelegyouStyle.setDimPercent(v);
        }

        @JavascriptInterface
        public void vibrate() {
            AndroidUtilities.runOnUIThread(() -> {
                if (web != null) {
                    try {
                        web.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP);
                    } catch (Throwable ignored) {
                    }
                }
            });
        }

        @JavascriptInterface
        public void setAccent(int v) {
            TelegyouTheme.setAccentIndex(v);
            AndroidUtilities.runOnUIThread(() -> {
                org.telegram.ui.ActionBar.Theme.refreshThemeColors();
                if (getParentLayout() != null) {
                    getParentLayout().rebuildAllFragmentViews(false, false);
                }
            });
        }

        @JavascriptInterface
        public void setBg(int v) {
            TelegyouTheme.setBgIndex(v);
            AndroidUtilities.runOnUIThread(() -> {
                org.telegram.ui.ActionBar.Theme.refreshThemeColors();
                if (getParentLayout() != null) {
                    getParentLayout().rebuildAllFragmentViews(false, false);
                }
            });
        }

        @JavascriptInterface
        public void setShowSeconds(boolean v) {
            TelegyouTheme.setShowSeconds(v);
        }

        @JavascriptInterface
        public void setArchiveNotify(boolean v) {
            TelegyouDeletedArchive.setNotifyEnabled(v);
        }

        @JavascriptInterface
        public void open(final String page) {
            AndroidUtilities.runOnUIThread(() -> {
                if (web == null) {
                    return;
                }
                if ("more".equals(page)) {
                    presentFragment(new TelegyouSettingsFragment());
                } else if ("archive".equals(page)) {
                    presentFragment(new TelegyouArchiveFragment());
                } else if ("admin".equals(page)) {
                    presentFragment(new TelegyouAdminFragment());
                } else if ("channel".equals(page)) {
                    Browser.openUrl(getParentActivity(), "https://t.me/telegyoumod");
                } else if ("chat".equals(page)) {
                    Browser.openUrl(getParentActivity(), "https://t.me/+VvfmgwAyxYM4Njcy");
                }
            });
        }
    }
}
TGYJAVA
python3 - <<'PY'
p = "TMessagesProj/src/main/java/org/telegram/ui/SettingsActivity.java"
s = open(p, encoding="utf-8").read()
old = "presentSettingFragment(new TelegyouSettingsFragment());"
new = "presentSettingFragment(new TelegyouWebFragment());"
if new not in s:
    if old not in s:
        raise SystemExit("Telegyou web: пункт настроек не найден")
    s = s.replace(old, new, 1)
    open(p, "w", encoding="utf-8").write(s)
p = "TMessagesProj/proguard-rules.pro"
s = open(p, encoding="utf-8").read()
if "TelegyouWebFragment" not in s:
    s += "\n-keepclassmembers class org.telegram.ui.TelegyouWebFragment$Bridge { @android.webkit.JavascriptInterface <methods>; }\n"
    open(p, "w", encoding="utf-8").write(s)
print("Telegyou web: новая страница подключена")
PY
