String buildLocalCastWebHtml() => r'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<meta name="referrer" content="strict-origin-when-cross-origin">
<title>Have to Study · Local Cast</title>
<link rel="icon" type="image/png" href="/favicon.png">
<link rel="apple-touch-icon" href="/favicon.png">
<link rel="stylesheet" href="/youtube.css">
<style>
  :root {
    --bg: #F4F7FC;
    --surface: #FFFFFF;
    --surface-var: #EDF2F7;
    --border: #E2E8F0;
    --text: #1E2638;
    --text-sec: #6B7280;
    --text-muted: #9CA3AF;
    --primary: #B74134;
    --primary-solid: #B74134;
    --primary-bg: #FBEBE8;
    --teal: #0D9488;
    --teal-bg: #E6FFFA;
    --indigo: #4F46E5;
    --indigo-bg: #EEF2FF;
    --info: #2563EB;
    --info-solid: #2563EB;
    --info-bg: #EFF6FF;
    --success: #16A34A;
    --danger: #DC2626;
    --shadow: 0 10px 30px rgba(30, 38, 56, 0.06);
  }
  [data-theme="dark"] {
    --bg: #0F172A;
    --surface: #1E293B;
    --surface-var: #334155;
    --border: #334155;
    --text: #F8FAFC;
    --text-sec: #94A3B8;
    --text-muted: #64748B;
    --primary: #F07167;
    --primary-solid: #B74134;
    --primary-bg: rgba(183, 65, 52, 0.22);
    --teal: #2DD4BF;
    --teal-bg: rgba(13, 148, 136, 0.22);
    --indigo: #818CF8;
    --indigo-bg: rgba(79, 70, 229, 0.22);
    --info: #60A5FA;
    --info-solid: #2563EB;
    --info-bg: rgba(37, 99, 235, 0.22);
    --success: #4ADE80;
    --danger: #F87171;
    --shadow: 0 14px 36px rgba(0, 0, 0, 0.35);
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg: #0F172A;
      --surface: #1E293B;
      --surface-var: #334155;
      --border: #334155;
      --text: #F8FAFC;
      --text-sec: #94A3B8;
      --text-muted: #64748B;
      --primary: #F07167;
      --primary-solid: #B74134;
      --primary-bg: rgba(183, 65, 52, 0.22);
      --teal: #2DD4BF;
      --teal-bg: rgba(13, 148, 136, 0.22);
      --indigo: #818CF8;
      --indigo-bg: rgba(79, 70, 229, 0.22);
      --info: #60A5FA;
      --info-solid: #2563EB;
      --info-bg: rgba(37, 99, 235, 0.22);
      --success: #4ADE80;
      --danger: #F87171;
      --shadow: 0 14px 36px rgba(0, 0, 0, 0.35);
    }
  }
  ::selection { background: var(--primary-bg); color: var(--text); }
  * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Inter, Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 20px 16px 64px;
    transition: background 0.2s, color 0.2s;
  }
  .shell { width: 100%; max-width: 520px; }
  .hidden { display: none !important; }
  .card {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 20px;
    padding: 20px;
    box-shadow: var(--shadow);
  }
  .topbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
    margin-bottom: 16px;
  }
  .brand { display: flex; align-items: center; gap: 10px; min-width: 0; }
  .brand-badge {
    width: 36px; height: 36px; border-radius: 11px;
    background: var(--primary-bg); color: var(--primary);
    display: flex; align-items: center; justify-content: center;
    font-weight: 900; font-size: 16px; flex-shrink: 0;
    overflow: hidden;
  }
  .brand-badge-img {
    width: 100%; height: 100%; object-fit: cover; display: block;
  }
  .brand-title { font-size: 15px; font-weight: 800; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .brand-sub { font-size: 11px; color: var(--text-sec); font-weight: 600; }
  .topbar-actions { display: flex; align-items: center; gap: 8px; flex-shrink: 0; }
  .conn-pill {
    display: inline-flex; align-items: center; gap: 6px;
    padding: 5px 10px; border-radius: 999px; font-size: 11px; font-weight: 800;
    background: var(--surface-var); color: var(--text-sec); border: 1px solid var(--border);
  }
  .conn-dot { width: 7px; height: 7px; border-radius: 50%; background: var(--text-muted); }
  .conn-pill.ok .conn-dot { background: var(--success); }
  .conn-pill.ok { color: var(--success); border-color: rgba(22, 163, 74, 0.3); }
  .conn-pill.warn .conn-dot { background: #F59E0B; }
  .icon-btn {
    width: 36px; height: 36px; border-radius: 10px;
    border: 1px solid var(--border); background: var(--surface);
    color: var(--text-sec); cursor: pointer;
    display: inline-flex; align-items: center; justify-content: center;
    font-size: 16px; transition: background 0.15s, color 0.15s;
  }
  .icon-btn:hover { background: var(--surface-var); color: var(--text); }

  /* Pairing View */
  .pair-stage {
    min-height: calc(100vh - 84px);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 12px 0;
  }
  .pair-card {
    width: 100%;
    max-width: 400px;
    padding: 28px 26px 24px;
    border-radius: 22px;
    text-align: left;
  }
  .pair-brand {
    display: flex;
    align-items: center;
    gap: 12px;
    padding-bottom: 18px;
    border-bottom: 1px solid var(--border);
  }
  .pair-brand-mark {
    width: 40px;
    height: 40px;
    border-radius: 12px;
    overflow: hidden;
    border: 1px solid var(--border);
    background: var(--primary-bg);
    flex-shrink: 0;
  }
  .pair-brand-mark img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    display: block;
  }
  .pair-brand-name {
    font-size: 14px;
    font-weight: 800;
    color: var(--text);
    line-height: 1.2;
  }
  .pair-brand-sub {
    font-size: 12px;
    font-weight: 600;
    color: var(--text-sec);
    margin-top: 2px;
  }
  .pair-title {
    font-size: 21px;
    font-weight: 800;
    letter-spacing: -0.025em;
    color: var(--text);
    margin-top: 22px;
    margin-bottom: 6px;
    line-height: 1.25;
  }
  .pair-desc {
    font-size: 13.5px;
    color: var(--text-sec);
    line-height: 1.5;
    margin-bottom: 22px;
  }
  .field { text-align: left; margin-bottom: 16px; }
  .field-label-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 8px;
  }
  .field label {
    display: block;
    font-size: 12px;
    font-weight: 700;
    color: var(--text-sec);
    margin-bottom: 7px;
  }
  .field-label-row label { margin-bottom: 0; }
  .pin-cells {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 12px;
  }
  .pin-cell {
    width: 100%;
    height: 76px;
    border-radius: 16px;
    border: 1.5px solid var(--border);
    background: var(--surface-var);
    color: var(--text);
    text-align: center;
    font-size: 32px;
    font-weight: 800;
    font-variant-numeric: tabular-nums;
    caret-color: var(--primary);
    outline: none;
    transition: border-color 0.16s ease, background 0.16s ease, box-shadow 0.16s ease;
  }
  .pin-cell::placeholder { color: var(--text-muted); opacity: 0.45; }
  .pin-cell:focus {
    border-color: var(--primary);
    background: var(--surface);
    box-shadow: 0 0 0 3px var(--primary-bg);
  }
  .pin-cell.filled {
    background: var(--surface);
    border-color: var(--text-muted);
  }
  .pin-cells.invalid .pin-cell {
    border-color: var(--danger);
    box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
  }
  @keyframes pinShake {
    0%, 100% { transform: translateX(0); }
    20% { transform: translateX(-6px); }
    45% { transform: translateX(6px); }
    70% { transform: translateX(-4px); }
    88% { transform: translateX(3px); }
  }
  .pin-cells.shake { animation: pinShake 0.34s cubic-bezier(0.36, 0.07, 0.19, 0.97); }
  @media (prefers-reduced-motion: reduce) {
    .pin-cells.shake { animation: none; }
  }
  .device-input-wrap { position: relative; display: flex; align-items: center; }
  .device-input-icon {
    position: absolute;
    left: 13px;
    width: 16px;
    height: 16px;
    color: var(--text-muted);
    pointer-events: none;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.9;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  .field input.device-input {
    width: 100%;
    height: 44px;
    border-radius: 12px;
    border: 1px solid var(--border);
    background: var(--surface-var);
    color: var(--text);
    padding: 0 14px 0 38px;
    font-size: 14px;
    font-weight: 600;
    outline: none;
    transition: border-color 0.16s ease, background 0.16s ease, box-shadow 0.16s ease;
  }
  .field input.device-input:focus {
    border-color: var(--primary);
    background: var(--surface);
    box-shadow: 0 0 0 3px var(--primary-bg);
  }
  .pair-err {
    display: flex;
    align-items: flex-start;
    gap: 8px;
    color: var(--danger);
    font-size: 12.5px;
    font-weight: 600;
    line-height: 1.4;
    margin-bottom: 14px;
    padding: 10px 12px;
    border-radius: 12px;
    background: rgba(220, 38, 38, 0.08);
    border: 1px solid rgba(220, 38, 38, 0.24);
  }
  .pair-err-icon {
    width: 15px;
    height: 15px;
    flex-shrink: 0;
    margin-top: 1px;
    fill: none;
    stroke: currentColor;
    stroke-width: 2;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  .pair-submit {
    background: var(--primary-solid);
    height: 48px;
    border-radius: 14px;
    font-size: 15px;
  }
  .pair-submit:hover:not(:disabled) { filter: brightness(1.06); }
  .pair-submit:focus-visible { outline: 2px solid var(--primary); outline-offset: 2px; }
  .pair-spinner {
    width: 16px;
    height: 16px;
    border: 2px solid rgba(255, 255, 255, 0.35);
    border-top-color: #FFFFFF;
    border-radius: 50%;
    animation: pairSpin 0.7s linear infinite;
  }
  @keyframes pairSpin { to { transform: rotate(360deg); } }
  .pair-footnote {
    margin-top: 18px;
    padding-top: 14px;
    border-top: 1px solid var(--border);
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 7px;
    font-size: 12px;
    font-weight: 600;
    color: var(--text-muted);
  }
  .pair-footnote svg {
    width: 14px;
    height: 14px;
    flex-shrink: 0;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.9;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  @media (max-width: 420px) {
    .pair-card { padding: 24px 20px 20px; }
    .pin-cell { height: 68px; font-size: 28px; }
  }

  /* Segmented Control */
  .segmented {
    display: grid; grid-template-columns: 1fr 1fr; gap: 6px;
    background: var(--surface-var); padding: 5px; border-radius: 14px;
    border: 1px solid var(--border); margin-bottom: 20px;
  }
  .seg-btn {
    height: 38px; border: none; border-radius: 10px; cursor: pointer;
    font-size: 13px; font-weight: 800; background: transparent; color: var(--text-sec);
    display: flex; align-items: center; justify-content: center; gap: 6px;
    transition: background 0.15s, color 0.15s, box-shadow 0.15s;
  }
  .seg-btn.active {
    background: var(--surface); color: var(--text);
    box-shadow: 0 2px 8px rgba(15, 23, 42, 0.08);
  }

  /* Timer Dial */
  .timer-section { display: flex; flex-direction: column; align-items: center; padding-top: 8px; }
  .dial-wrap { position: relative; width: 236px; height: 236px; margin-bottom: 16px; }
  .dial-svg { width: 100%; height: 100%; transform: rotate(-90deg); }
  .dial-track { fill: none; stroke: var(--surface-var); stroke-width: 12; }
  .dial-prog {
    fill: none; stroke: var(--primary); stroke-width: 12;
    stroke-linecap: round; transition: stroke-dashoffset 0.25s linear, stroke 0.2s;
  }
  .dial-center {
    position: absolute; inset: 0;
    display: flex; flex-direction: column; align-items: center; justify-content: center;
    text-align: center; padding: 0 24px;
  }
  .dial-time {
    font-size: 46px; font-weight: 900; letter-spacing: -1.5px;
    font-variant-numeric: tabular-nums; line-height: 1.05;
  }
  .dial-sub { font-size: 12.5px; font-weight: 600; color: var(--text-sec); margin-top: 6px; }

  .cycles-row { display: flex; align-items: center; justify-content: center; gap: 6px; flex-wrap: wrap; margin-bottom: 12px; }
  .cycle-pill { height: 8px; width: 9px; border-radius: 4px; background: var(--surface-var); transition: width 0.2s, background 0.2s; }
  .cycle-pill.done { background: var(--teal); }
  .cycle-pill.curr { width: 24px; background: var(--primary); }
  .est-finish-pill {
    display: inline-flex; align-items: center; justify-content: center; gap: 6px;
    padding: 5px 12px; border-radius: 999px; font-size: 12px; font-weight: 700;
    background: var(--surface-var); color: var(--text-sec); border: 1px solid var(--border);
    font-variant-numeric: tabular-nums; margin-bottom: 18px;
  }

  /* Buttons */
  .btn-primary {
    width: 100%; height: 52px; border: none; border-radius: 16px;
    background: var(--primary); color: #FFFFFF;
    font-size: 16px; font-weight: 800; cursor: pointer;
    display: inline-flex; align-items: center; justify-content: center; gap: 8px;
    transition: opacity 0.15s, transform 0.08s;
  }
  .btn-primary:active { transform: scale(0.99); }
  .btn-primary:disabled { opacity: 0.55; cursor: not-allowed; }
  .btn-row { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; width: 100%; margin-top: 12px; }
  .btn-outline {
    height: 44px; border-radius: 13px; border: 1px solid var(--border);
    background: var(--surface); color: var(--text);
    font-size: 13.5px; font-weight: 700; cursor: pointer; padding: 0 12px;
    display: inline-flex; align-items: center; justify-content: center; gap: 6px;
    white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
  }
  .btn-outline:hover { background: var(--surface-var); }
  .btn-danger-outline {
    height: 44px; width: 100%; border-radius: 13px;
    border: 1px solid rgba(220, 38, 38, 0.45);
    background: var(--surface); color: var(--danger);
    font-size: 13.5px; font-weight: 700; cursor: pointer; padding: 0 12px;
    display: inline-flex; align-items: center; justify-content: center; gap: 6px;
  }
  .btn-danger-outline:hover { background: var(--surface-var); }
  .btn-success {
    width: 100%; height: 46px; border: none; border-radius: 13px;
    background: var(--success); color: #FFFFFF;
    font-size: 14px; font-weight: 800; cursor: pointer;
    display: inline-flex; align-items: center; justify-content: center; gap: 8px;
  }
  .btn-continue {
    width: 100%; height: 42px; border: none; border-radius: 12px;
    background: transparent; color: var(--text);
    font-size: 13.5px; font-weight: 700; cursor: pointer;
    display: inline-flex; align-items: center; justify-content: center; gap: 6px;
  }
  .btn-continue:hover { background: var(--surface-var); }
  .unb-summary {
    background: var(--surface-var); border: 1px solid var(--border);
    border-radius: 14px; padding: 12px 14px; display: flex;
    align-items: center; justify-content: space-between; gap: 10px;
  }
  .unb-summary-time { font-size: 18px; font-weight: 900; font-variant-numeric: tabular-nums; }
  .unb-summary-sub { font-size: 12px; font-weight: 700; color: var(--text-sec); }
  .btn-link {
    margin-top: 10px; background: none; border: none; color: var(--text-sec);
    font-size: 13px; font-weight: 600; cursor: pointer; padding: 6px 10px;
  }
  .btn-link:hover { color: var(--danger); }

  /* Activity Card */
  .act-card { margin-top: 18px; }
  .act-head { display: flex; align-items: center; gap: 12px; }
  .sub-icon {
    width: 40px; height: 40px; border-radius: 11px; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 16px;
  }
  .sub-meta { flex: 1; min-width: 0; }
  .sub-name { font-size: 15px; font-weight: 800; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .sub-code { font-size: 12px; color: var(--text-muted); font-weight: 600; margin-top: 1px; }
  .change-btn {
    border: 1px solid var(--border); background: var(--surface-var); color: var(--primary);
    font-size: 12.5px; font-weight: 800; padding: 7px 12px; border-radius: 10px; cursor: pointer; flex-shrink: 0;
  }
  .divider { height: 1px; background: var(--border); margin: 13px 0; }
  .evt-top { display: flex; align-items: center; justify-content: space-between; gap: 8px; flex-wrap: wrap; margin-bottom: 6px; }
  .evt-chip { font-size: 11px; font-weight: 800; padding: 3px 8px; border-radius: 6px; }
  .evt-prog { font-size: 12px; font-weight: 700; font-variant-numeric: tabular-nums; }
  .evt-title { font-size: 14.5px; font-weight: 800; margin-bottom: 3px; }
  .evt-due { font-size: 12px; color: var(--text-sec); font-variant-numeric: tabular-nums; }
  .evt-empty { font-size: 12.5px; color: var(--text-sec); }

  /* Modals */
  .backdrop {
    position: fixed; inset: 0; background: rgba(15, 23, 42, 0.52);
    display: flex; align-items: flex-end; justify-content: center;
    z-index: 50; padding: 16px;
  }
  @media (min-width: 560px) { .backdrop { align-items: center; } }
  .modal {
    background: var(--surface); border: 1px solid var(--border);
    border-radius: 22px; width: 100%; max-width: 480px; max-height: 82vh;
    display: flex; flex-direction: column; overflow: hidden; box-shadow: var(--shadow);
  }
  .modal-head {
    padding: 16px 18px; border-bottom: 1px solid var(--border);
    display: flex; align-items: center; justify-content: space-between;
  }
  .modal-title { font-size: 17px; font-weight: 800; }
  .modal-body { padding: 14px 18px 18px; overflow-y: auto; display: flex; flex-direction: column; gap: 10px; }
  .opt-group { border: 1px solid var(--border); border-radius: 14px; overflow: hidden; }
  .opt-item {
    width: 100%; background: var(--surface); border: none; color: var(--text);
    padding: 12px 14px; text-align: left; cursor: pointer;
    display: flex; align-items: center; justify-content: space-between; gap: 10px;
    border-bottom: 1px solid var(--border);
  }
  .opt-item:last-child { border-bottom: none; }
  .opt-item:hover { background: var(--surface-var); }
  .opt-item.selected { background: var(--primary-bg); }
  .opt-left { display: flex; align-items: center; gap: 10px; min-width: 0; flex: 1; }
  .opt-dot { width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }
  .opt-texts { min-width: 0; flex: 1; }
  .opt-name { font-size: 13.5px; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .opt-sub { font-size: 11.5px; color: var(--text-sec); margin-top: 2px; }
  .check-mark { color: var(--primary); font-weight: 900; font-size: 15px; flex-shrink: 0; }

  /* Quick Settings rows */
  .qs-row { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 8px 0; }
  .qs-texts { display: flex; flex-direction: column; gap: 2px; min-width: 0; flex: 1; }
  .qs-label { font-size: 13.5px; font-weight: 700; }
  .qs-sub { font-size: 11.5px; color: var(--text-sec); line-height: 1.3; }
  .stepper { display: inline-flex; align-items: center; gap: 8px; background: var(--surface-var); padding: 4px; border-radius: 10px; border: 1px solid var(--border); flex-shrink: 0; }
  .step-btn { width: 30px; height: 30px; border-radius: 8px; border: none; background: var(--surface); color: var(--text); font-weight: 800; cursor: pointer; }
  .step-val { min-width: 48px; text-align: center; font-size: 13px; font-weight: 800; font-variant-numeric: tabular-nums; }
  .qs-switch {
    position: relative; width: 46px; height: 26px; border-radius: 999px;
    border: 1px solid var(--border); background: var(--surface-var);
    cursor: pointer; padding: 0; flex-shrink: 0; transition: background 0.18s, border-color 0.18s;
  }
  .qs-switch.on { background: var(--primary); border-color: var(--primary); }
  .qs-switch-thumb {
    position: absolute; top: 2px; left: 2px; width: 20px; height: 20px;
    border-radius: 50%; background: #FFFFFF;
    box-shadow: 0 1px 4px rgba(0, 0, 0, 0.22);
    transition: transform 0.18s;
  }
  .qs-switch.on .qs-switch-thumb { transform: translateX(20px); }

  /* Floating Stop Alarm FAB & Toast */
  .alarm-fab {
    position: fixed; bottom: 22px; right: 22px;
    background: var(--primary); color: #FFFFFF; border: none;
    height: 48px; padding: 0 20px; border-radius: 999px;
    font-size: 14px; font-weight: 800; cursor: pointer;
    display: inline-flex; align-items: center; gap: 8px;
    box-shadow: 0 10px 26px rgba(236, 91, 19, 0.38);
    z-index: 95;
  }
  .toast {
    position: fixed; bottom: 22px; left: 50%; transform: translateX(-50%);
    background: #0F172A; color: #FFFFFF; padding: 11px 18px; border-radius: 12px;
    font-size: 13px; font-weight: 700; box-shadow: 0 10px 25px rgba(0,0,0,0.25);
    z-index: 90; max-width: 90vw; text-align: center;
  }
  .toast.err { background: #B91C1C; }
</style>
</head>
<body>
<div class="shell">
  <!-- PAIRING GATE -->
  <div id="pairView" class="pair-stage">
    <div class="card pair-card">
      <div class="pair-brand">
        <div class="pair-brand-mark">
          <img src="/favicon.png" alt="Have to Study">
        </div>
        <div>
          <div class="pair-brand-name">Have to Study</div>
          <div class="pair-brand-sub">Local Cast</div>
        </div>
      </div>

      <h1 class="pair-title" id="pairTitle">Enter pairing PIN</h1>
      <p class="pair-desc" id="pairDesc">Type the 3-digit code shown in Local Cast on your phone to connect this browser.</p>

      <form id="pairForm" novalidate>
        <div class="field">
          <div class="field-label-row">
            <label for="pinDigit0" id="pinLabel">3-digit PIN</label>
          </div>
          <div id="pinCells" class="pin-cells" role="group" aria-labelledby="pinLabel">
            <input id="pinDigit0" class="pin-cell" type="text" inputmode="numeric" pattern="[0-9]*" autocomplete="one-time-code" maxlength="3" placeholder="0" aria-label="PIN digit 1 of 3">
            <input id="pinDigit1" class="pin-cell" type="text" inputmode="numeric" pattern="[0-9]*" autocomplete="off" maxlength="1" placeholder="0" aria-label="PIN digit 2 of 3">
            <input id="pinDigit2" class="pin-cell" type="text" inputmode="numeric" pattern="[0-9]*" autocomplete="off" maxlength="1" placeholder="0" aria-label="PIN digit 3 of 3">
          </div>
        </div>

        <div class="field">
          <label for="deviceInput" id="deviceLabel">Device name</label>
          <div class="device-input-wrap">
            <svg class="device-input-icon" viewBox="0 0 24 24" aria-hidden="true">
              <rect x="3" y="4" width="18" height="12" rx="2"/>
              <path d="M2 20h20"/>
              <path d="M9 16v4M15 16v4"/>
            </svg>
            <input id="deviceInput" class="device-input" type="text" maxlength="40" placeholder="Desktop Browser">
          </div>
        </div>

        <div class="pair-err hidden" id="pairErrorBox" role="alert">
          <svg class="pair-err-icon" viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="12" cy="12" r="9"/>
            <path d="M12 8v5"/>
            <circle cx="12" cy="16.5" r="0.6" fill="currentColor"/>
          </svg>
          <span id="pairError"></span>
        </div>

        <button type="submit" class="btn-primary pair-submit" id="pairSubmitBtn">
          <span class="pair-spinner hidden" id="pairSpinner" aria-hidden="true"></span>
          <span id="pairSubmitLabel">Connect browser</span>
        </button>
      </form>

      <div class="pair-footnote">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path d="M5 12.55a11 11 0 0 1 14.08 0"/>
          <path d="M8.53 16.11a6 6 0 0 1 6.95 0"/>
          <circle cx="12" cy="19.5" r="0.8" fill="currentColor"/>
        </svg>
        <span id="pairFootnote">Local Wi-Fi only · No internet required</span>
      </div>
    </div>
  </div>

  <!-- MAIN CONTROLLER -->
  <div id="appView" class="hidden">
    <header class="topbar">
      <div class="brand">
        <div class="brand-badge">
          <img src="/favicon.png" alt="Have to Study" class="brand-badge-img">
        </div>
        <div>
          <div class="brand-title">Have to Study</div>
          <div class="brand-sub">Local Cast</div>
        </div>
      </div>
      <div class="topbar-actions">
        <div id="connPill" class="conn-pill"><span class="conn-dot"></span><span id="connText">Connecting…</span></div>
        <button id="ytToggleBtn" class="yt-toggle-btn" type="button" aria-expanded="false" aria-controls="ytPane">
          <svg class="yt-svg" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="5" width="19" height="14" rx="4"/><polygon points="10,9 15.5,12 10,15" fill="currentColor" stroke="none"/></svg>
          <span id="ytToggleLabel">YouTube</span>
        </button>
        <button id="openSettingsBtn" class="icon-btn" title="Quick settings" aria-label="Quick settings">⚙</button>
        <button id="disconnectBtn" class="icon-btn" title="Disconnect" aria-label="Disconnect">✕</button>
      </div>
    </header>

    <div class="cast-workspace">
      <!-- YOUTUBE MAIN CONTENT AREA -->
      <main id="ytPane" class="cast-youtube-pane hidden">
        <section class="card yt-surface" aria-label="YouTube player">
          <!-- Slim source bar + view mode switch -->
          <div class="yt-toolbar">
            <form id="ytUrlForm" class="yt-url-form" novalidate>
              <div class="yt-input-wrap">
                <svg class="yt-input-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>
                <input id="ytUrlInput" class="yt-url-input" type="text" inputmode="url" placeholder="Paste a YouTube video or playlist URL" autocomplete="off" spellcheck="false">
                <button id="ytClearBtn" class="yt-input-clear hidden" type="button" title="Clear" aria-label="Clear">
                  <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><path d="M18 6 6 18M6 6l12 12"/></svg>
                </button>
              </div>
              <button id="ytLoadBtn" class="yt-load-btn" type="submit">Load</button>
            </form>

            <div class="yt-view-seg" role="group" aria-label="Viewing mode">
              <button id="ytModeVideoBtn" class="yt-view-btn active" type="button">
                <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="5" width="19" height="14" rx="2.5"/><polygon points="10,9.2 15,12 10,14.8" fill="currentColor" stroke="none"/></svg>
                <span id="ytModeVideoLabel">Video</span>
              </button>
              <button id="ytModeAudioBtn" class="yt-view-btn" type="button">
                <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 18v-6a9 9 0 0 1 18 0v6"/><path d="M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z"/></svg>
                <span id="ytModeAudioLabel">Audio</span>
              </button>
            </div>
          </div>

          <div id="ytErrorBanner" class="yt-banner error hidden" role="alert"></div>
          <div id="ytSkipBanner" class="yt-banner info hidden" role="status">
            <span id="ytSkipText"></span>
            <button id="ytSkipCloseBtn" class="yt-banner-close" type="button" title="Dismiss" aria-label="Dismiss">
              <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><path d="M18 6 6 18M6 6l12 12"/></svg>
            </button>
          </div>
          <div id="ytAutoplayBanner" class="yt-banner autoplay hidden" role="status">
            <span id="ytAutoplayText">Browser blocked autoplay. Click to enable playback.</span>
            <button id="ytAutoplayBtn" class="yt-banner-btn" type="button">Enable playback</button>
          </div>

          <!-- Video / Audio-Only Stage (iframe stays mounted in DOM) -->
          <div class="yt-stage-shell">
            <div id="ytEmptyStage" class="yt-empty-stage">
              <svg class="yt-empty-svg" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="4.5" width="19" height="15" rx="3"/><polygon points="10,9 15.5,12 10,15" fill="currentColor" stroke="none"/></svg>
              <div id="ytEmptyTitle" class="yt-empty-title">Paste a YouTube video or playlist URL</div>
              <div id="ytEmptyDesc" class="yt-empty-desc">Follows your Pomodoro timer and pauses on breaks unless enabled below.</div>
            </div>

            <div id="ytVideoWrap" class="yt-video-wrap hidden">
              <div id="ytPlayerMount" class="yt-player-mount"></div>
            </div>

            <div id="ytAudioCard" class="yt-audio-card hidden">
              <div id="ytAudioArt" class="yt-audio-art">
                <svg class="yt-svg" viewBox="0 0 24 24" aria-hidden="true"><path d="M9 18V5l12-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="16" r="3"/></svg>
              </div>
              <div class="yt-audio-meta">
                <div id="ytAudioTitle" class="yt-audio-title">YouTube</div>
                <div id="ytAudioSub" class="yt-audio-sub">Audio playback active</div>
              </div>
              <div class="yt-audio-actions">
                <span id="ytAudioPlaylistBadge" class="yt-audio-pl-badge hidden"></span>
                <button id="ytShowVideoBtn" class="yt-ghost-btn" type="button">Show video</button>
              </div>
            </div>
          </div>

          <!-- Integrated Playback Controls -->
          <div id="ytControlsBox" class="yt-controls-box hidden">
            <div id="ytMetaBar" class="yt-meta-bar">
              <div id="ytTrackTitle" class="yt-track-title">YouTube</div>
              <span id="ytPlaylistBadge" class="yt-playlist-badge hidden"></span>
            </div>

            <div class="yt-seek-row">
              <span id="ytCurTime" class="yt-time-lbl">0:00</span>
              <input id="ytSeekSlider" class="yt-slider" type="range" min="0" max="100" value="0" aria-label="Seek">
              <span id="ytDurTime" class="yt-time-lbl right">0:00</span>
            </div>

            <div class="yt-deck-row">
              <div class="yt-transport-group">
                <button id="ytShuffleBtn" class="yt-icon-ctrl hidden" type="button" title="Shuffle playlist" aria-label="Shuffle playlist">
                  <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><polyline points="16 3 21 3 21 8"/><line x1="4" y1="20" x2="21" y2="3"/><polyline points="21 16 21 21 16 21"/><line x1="15" y1="15" x2="21" y2="21"/><line x1="4" y1="4" x2="9" y2="9"/></svg>
                </button>
                <button id="ytPrevBtn" class="yt-icon-ctrl hidden" type="button" title="Previous" aria-label="Previous">
                  <svg class="yt-svg" viewBox="0 0 24 24" aria-hidden="true"><polygon points="19 20 9 12 19 4 19 20" fill="currentColor" stroke="none"/><line x1="5" y1="19" x2="5" y2="5"/></svg>
                </button>
                <button id="ytPlayPauseBtn" class="yt-play-btn" type="button" title="Play / Pause" aria-label="Play / Pause">
                  <svg id="ytIconPlay" class="yt-svg" viewBox="0 0 24 24" aria-hidden="true"><polygon points="6.5 4.5 19.5 12 6.5 19.5" fill="currentColor" stroke="none"/></svg>
                  <svg id="ytIconPause" class="yt-svg hidden" viewBox="0 0 24 24" aria-hidden="true"><rect x="6" y="4.5" width="4" height="15" rx="1" fill="currentColor" stroke="none"/><rect x="14" y="4.5" width="4" height="15" rx="1" fill="currentColor" stroke="none"/></svg>
                </button>
                <button id="ytNextBtn" class="yt-icon-ctrl hidden" type="button" title="Next" aria-label="Next">
                  <svg class="yt-svg" viewBox="0 0 24 24" aria-hidden="true"><polygon points="5 4 15 12 5 20 5 4" fill="currentColor" stroke="none"/><line x1="19" y1="5" x2="19" y2="19"/></svg>
                </button>
                <button id="ytLoopBtn" class="yt-icon-ctrl hidden" type="button" title="Loop" aria-label="Loop">
                  <svg class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/></svg>
                </button>
              </div>

              <div class="yt-volume-group">
                <button id="ytMuteBtn" class="yt-icon-ctrl" type="button" title="Mute / Unmute" aria-label="Mute / Unmute">
                  <svg id="ytIconVol" class="yt-svg sm" viewBox="0 0 24 24" aria-hidden="true"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><path d="M15.54 8.46a5 5 0 0 1 0 7.07"/><path d="M19.07 4.93a10 10 0 0 1 0 14.14"/></svg>
                  <svg id="ytIconMuted" class="yt-svg sm hidden" viewBox="0 0 24 24" aria-hidden="true"><polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"/><line x1="23" y1="9" x2="17" y2="15"/><line x1="17" y1="9" x2="23" y2="15"/></svg>
                </button>
                <input id="ytVolumeSlider" class="yt-vol-slider" type="range" min="0" max="100" value="80" aria-label="Volume">
                <select id="ytRateSelect" class="yt-rate-select" aria-label="Playback speed">
                  <option value="1" selected>1×</option>
                </select>
              </div>
            </div>
          </div>

          <!-- Quiet Sync Footer -->
          <div class="yt-footer-row">
            <div id="ytSyncPill" class="yt-sync-status">
              <span class="yt-sync-dot" aria-hidden="true"></span>
              <span id="ytSyncText">Timer sync ready</span>
            </div>
            <label class="yt-break-toggle" for="ytContinueBreaksSwitch">
              <span id="ytContinueBreaksTitle" class="yt-break-label">Continue during breaks</span>
              <button id="ytContinueBreaksSwitch" type="button" role="switch" aria-checked="false" class="yt-switch">
                <span class="yt-switch-thumb"></span>
              </button>
            </label>
          </div>
        </section>
      </main>

      <!-- EXISTING POMODORO SIDE PANEL (PRESERVED) -->
      <aside class="cast-timer-pane">
    <div class="card">
      <div class="segmented">
        <button id="segPomodoro" class="seg-btn active" type="button">⏱ <span id="lblModePomodoro">Pomodoro</span></button>
        <button id="segUnbounded" class="seg-btn" type="button">∞ <span id="lblModeUnbounded">Unbounded</span></button>
      </div>

      <div class="timer-section">
        <div class="dial-wrap">
          <svg class="dial-svg" viewBox="0 0 220 220">
            <circle class="dial-track" cx="110" cy="110" r="96"></circle>
            <circle id="dialProg" class="dial-prog" cx="110" cy="110" r="96" stroke-dasharray="603.19" stroke-dashoffset="0"></circle>
          </svg>
          <div class="dial-center">
            <div id="dialTime" class="dial-time">25:00</div>
            <div id="dialSub" class="dial-sub">Cycle 1 of 4</div>
          </div>
        </div>

        <div id="cyclesRow" class="cycles-row"></div>
        <div id="estFinishPill" class="est-finish-pill hidden"></div>

        <button id="primaryActionBtn" class="btn-primary" type="button">Start</button>

        <div class="btn-row">
          <button id="resetBtn" class="btn-outline" type="button">↺ <span id="lblReset">Reset</span></button>
          <button id="secondaryActionBtn" class="btn-outline" type="button">⏭ <span id="lblSecondary">Go to break</span></button>
        </div>

        <button id="cancelPomodoroBtn" class="btn-link" type="button">✕ <span id="lblCancelPomodoro">Finish and reset</span></button>
      </div>
    </div>

    <!-- ACTIVE SUBJECT / ACTIVITY -->
    <div class="card act-card">
      <div class="act-head">
        <div id="subBadge" class="sub-icon">📚</div>
        <div class="sub-meta">
          <div id="subName" class="sub-name">General / Free study</div>
          <div id="subCode" class="sub-code hidden"></div>
        </div>
        <button id="changeActivityBtn" class="change-btn" type="button">Change</button>
      </div>
      <div class="divider"></div>
      <div id="eventBlock" class="hidden">
        <div class="evt-top">
          <span id="evtChip" class="evt-chip"></span>
          <span id="evtProg" class="evt-prog"></span>
        </div>
        <div id="evtTitle" class="evt-title"></div>
        <div id="evtDue" class="evt-due"></div>
      </div>
      <div id="eventEmpty" class="evt-empty">Studying without a specific activity</div>
    </div>
      </aside>
    </div>
  </div>
</div>

<!-- ACTIVITY PICKER MODAL -->
<div id="activityModal" class="backdrop hidden">
  <div class="modal">
    <div class="modal-head">
      <div id="actModalTitle" class="modal-title">Select activity</div>
      <button id="closeActModal" class="icon-btn" type="button">✕</button>
    </div>
    <div id="activityList" class="modal-body"></div>
  </div>
</div>

<!-- QUICK SETTINGS MODAL -->
<div id="settingsModal" class="backdrop hidden">
  <div class="modal">
    <div class="modal-head">
      <div id="qsModalTitle" class="modal-title">Quick settings</div>
      <button id="closeQsModal" class="icon-btn" type="button">✕</button>
    </div>
    <div id="qsBody" class="modal-body"></div>
  </div>
</div>

<!-- UNBOUNDED FINISH MODAL -->
<div id="unboundedCancelModal" class="backdrop hidden">
  <div class="modal" style="max-width: 400px;">
    <div class="modal-head">
      <div id="unbCancelTitle" class="modal-title">Finish unbounded session?</div>
      <button id="closeUnbCancelModal" class="icon-btn" type="button">✕</button>
    </div>
    <div class="modal-body">
      <div id="unbCancelBody" style="font-size: 13px; color: var(--text-sec); line-height: 1.45;"></div>
      <div class="unb-summary">
        <div id="unbCancelTarget" class="unb-summary-sub"></div>
        <div id="unbCancelTime" class="unb-summary-time">00:00</div>
      </div>
      <button id="unbSaveExitBtn" class="btn-success" type="button">✓ <span id="lblUnbSaveExit">Save and exit</span></button>
      <button id="unbDiscardBtn" class="btn-danger-outline" type="button">🗑 <span id="lblUnbDiscard">Discard session</span></button>
      <button id="unbContinueBtn" class="btn-continue" type="button">← <span id="lblUnbContinue">Continue session</span></button>
    </div>
  </div>
</div>

<button id="stopAlarmFab" class="alarm-fab hidden" type="button">🔇 <span id="lblStopAlarm">Stop alarm</span></button>
<div id="toastEl" class="toast hidden"></div>

<script>
(() => {
  const TOKEN_KEY = 'hts_local_cast_token';
  const DEVICE_KEY = 'hts_local_cast_device';
  const DYN_TITLE_KEY = 'hts_local_cast_dynamic_title';
  const CIRCUMFERENCE = 2 * Math.PI * 96;
  const BASE_DOC_TITLE = 'Have to Study · Local Cast';

  let token = sessionStorage.getItem(TOKEN_KEY) || '';
  let dynamicTabTitle = localStorage.getItem(DYN_TITLE_KEY) !== 'false';
  let ws = null;
  let reconnectTimer = null;
  let pingTimer = null;
  let dialTickTimer = null;
  let reconnectDelay = 600;
  let latestState = null;
  let pomoTargetEndPerf = null;
  let unbStartPerf = null;
  let lastAnchorKey = '';
  let lastServerMsgPerf = 0;

  // Audio & OS notification state
  let audioCtx = null;
  let activeAudioNodes = [];
  let alarmEndTimer = null;
  let titleFlashTimer = null;
  let lastCompletionTs = 0;

  const $ = (id) => document.getElementById(id);

  // Unlock Web Audio API on first user gesture so background timer completions can play sound
  function ensureAudioContext() {
    const Ctx = window.AudioContext || window.webkitAudioContext;
    if (!Ctx) return null;
    if (!audioCtx) {
      try { audioCtx = new Ctx(); } catch (_) { return null; }
    }
    if (audioCtx.state === 'suspended') {
      audioCtx.resume().catch(() => {});
    }
    return audioCtx;
  }

  ['pointerdown', 'keydown', 'touchstart'].forEach((evtName) => {
    window.addEventListener(evtName, () => { ensureAudioContext(); }, { passive: true });
  });

  function stopCompletionAlarm(notifyMobile = false) {
    clearTimeout(alarmEndTimer);
    alarmEndTimer = null;
    for (const node of activeAudioNodes) {
      try { node.stop && node.stop(); } catch (_) {}
      try { node.disconnect && node.disconnect(); } catch (_) {}
    }
    activeAudioNodes = [];
    $('stopAlarmFab').classList.add('hidden');
    stopTitleFlash();
    if (notifyMobile && ws && ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify({ type: 'command', action: 'stop_alarm', payload: {} }));
    }
  }

  function playCompletionAlarm(completedPhase) {
    stopCompletionAlarm(false);
    const ctx = ensureAudioContext();
    if (!ctx) return;

    // Distinct melodic bell chime for Focus end vs Break end (~4.4s)
    const isFocusEnd = completedPhase === 'focus';
    const notes = isFocusEnd
      ? [
          { f: 523.25, t: 0.00, d: 0.55 }, // C5
          { f: 659.25, t: 0.22, d: 0.55 }, // E5
          { f: 783.99, t: 0.44, d: 0.65 }, // G5
          { f: 1046.50, t: 0.70, d: 1.15 }, // C6
          { f: 523.25, t: 2.10, d: 0.55 },
          { f: 659.25, t: 2.32, d: 0.55 },
          { f: 783.99, t: 2.54, d: 0.65 },
          { f: 1046.50, t: 2.80, d: 1.35 }
        ]
      : [
          { f: 880.00, t: 0.00, d: 0.50 }, // A5
          { f: 659.25, t: 0.28, d: 0.50 }, // E5
          { f: 880.00, t: 0.58, d: 0.55 }, // A5
          { f: 1108.73, t: 0.88, d: 1.05 }, // C#6
          { f: 880.00, t: 2.15, d: 0.50 },
          { f: 659.25, t: 2.43, d: 0.50 },
          { f: 880.00, t: 2.73, d: 0.55 },
          { f: 1108.73, t: 3.03, d: 1.20 }
        ];

    const baseNow = ctx.currentTime + 0.02;
    for (const n of notes) {
      const start = baseNow + n.t;
      const stop = start + n.d;

      // Fundamental warm tone + bell harmonic overtone
      const osc1 = ctx.createOscillator();
      const osc2 = ctx.createOscillator();
      const gain = ctx.createGain();

      osc1.type = 'sine';
      osc1.frequency.setValueAtTime(n.f, start);

      osc2.type = 'triangle';
      osc2.frequency.setValueAtTime(n.f * 2, start);

      const overtoneGain = ctx.createGain();
      overtoneGain.gain.setValueAtTime(0.22, start);

      gain.gain.setValueAtTime(0.0001, start);
      gain.gain.exponentialRampToValueAtTime(0.36, start + 0.025);
      gain.gain.exponentialRampToValueAtTime(0.0008, stop);

      osc1.connect(gain);
      osc2.connect(overtoneGain);
      overtoneGain.connect(gain);
      gain.connect(ctx.destination);

      osc1.start(start);
      osc2.start(start);
      osc1.stop(stop + 0.03);
      osc2.stop(stop + 0.03);

      activeAudioNodes.push(osc1, osc2, gain, overtoneGain);
    }

    $('lblStopAlarm').textContent = latestState?.strings?.stopAlarm || 'Stop alarm';
    $('stopAlarmFab').classList.remove('hidden');
    alarmEndTimer = setTimeout(() => {
      stopCompletionAlarm(false);
    }, 4600);
  }

  function computeStandardDocTitle(liveSecOverride) {
    if (!dynamicTabTitle || !latestState) return BASE_DOC_TITLE;
    const s = latestState;
    const str = s.strings || {};
    const sec = typeof liveSecOverride === 'number' ? liveSecOverride : computeLiveSeconds();
    const timeStr = formatMMSS(sec);
    let typeLabel;
    if (s.mode === 'unbounded') {
      typeLabel = str.tabTypeUnbounded || str.modeUnbounded || 'Unbounded';
    } else {
      const phase = s.pomodoro?.phase;
      if (phase === 'shortBreak') {
        typeLabel = str.tabTypeShortBreak || 'Short Break';
      } else if (phase === 'longBreak') {
        typeLabel = str.tabTypeLongBreak || 'Long Break';
      } else {
        typeLabel = str.tabTypePomodoro || str.modePomodoro || 'Pomodoro';
      }
    }
    return timeStr + ' · ' + typeLabel;
  }

  function refreshDocumentTitle(liveSecOverride) {
    if (titleFlashTimer) return;
    const nextTitle = computeStandardDocTitle(liveSecOverride);
    if (document.title !== nextTitle) {
      document.title = nextTitle;
    }
  }

  function startTitleFlash(alertTitle) {
    stopTitleFlash();
    let toggle = true;
    document.title = '🔔 ' + alertTitle;
    titleFlashTimer = setInterval(() => {
      if (document.visibilityState === 'visible' && document.hasFocus()) {
        stopTitleFlash();
        return;
      }
      document.title = toggle ? ('🔔 ' + alertTitle) : computeStandardDocTitle();
      toggle = !toggle;
    }, 1100);
  }

  function stopTitleFlash() {
    if (titleFlashTimer) {
      clearInterval(titleFlashTimer);
      titleFlashTimer = null;
    }
    const nextTitle = computeStandardDocTitle();
    if (document.title !== nextTitle) {
      document.title = nextTitle;
    }
  }

  window.addEventListener('focus', stopTitleFlash);

  function dispatchCompletionAlert(title, body) {
    showToast('🔔 ' + title + ' — ' + body, false);
    if (!document.hasFocus()) {
      startTitleFlash(title);
    }
  }

  function handlePhaseCompletedEvent(msg) {
    const ts = Number(msg.timestampMs || Date.now());
    if (Math.abs(ts - lastCompletionTs) < 1500) return;
    lastCompletionTs = ts;

    playCompletionAlarm(msg.completedPhase || 'focus');
    dispatchCompletionAlert(
      msg.title || 'Timer finished!',
      msg.body || ''
    );
  }

  $('stopAlarmFab').onclick = () => {
    stopCompletionAlarm(true);
  };

  function suggestDeviceName() {
    const saved = localStorage.getItem(DEVICE_KEY);
    if (saved) return saved;
    const ua = navigator.userAgent || '';
    if (/Mac/i.test(ua)) return 'Mac Browser';
    if (/Win/i.test(ua)) return 'Windows Browser';
    if (/Linux/i.test(ua)) return 'Linux Browser';
    if (/iPad|Tablet/i.test(ua)) return 'Tablet Browser';
    return 'Web Browser';
  }
  $('deviceInput').value = suggestDeviceName();

  let toastTimeout = null;
  function showToast(msg, isErr = false) {
    const el = $('toastEl');
    el.textContent = msg;
    el.classList.toggle('err', !!isErr);
    el.classList.remove('hidden');
    clearTimeout(toastTimeout);
    toastTimeout = setTimeout(() => el.classList.add('hidden'), 4200);
  }

  function formatMMSS(totalSec) {
    const s = Math.max(0, Math.floor(totalSec));
    const hrs = Math.floor(s / 3600);
    const mins = Math.floor((s % 3600) / 60);
    const secs = s % 60;
    const mm = String(mins).padStart(2, '0');
    const ss = String(secs).padStart(2, '0');
    if (hrs > 0) return String(hrs).padStart(2, '0') + ':' + mm + ':' + ss;
    return mm + ':' + ss;
  }

  function setConnStatus(kind, label) {
    const pill = $('connPill');
    pill.classList.remove('ok', 'warn');
    if (kind === 'ok') pill.classList.add('ok');
    if (kind === 'warn') pill.classList.add('warn');
    $('connText').textContent = label;
  }

  const isBrowserEs = /^es\b/i.test(navigator.language || '');
  const pairI18n = isBrowserEs
    ? {
        title: 'Introduce el PIN de vinculación',
        desc: 'Escribe el código de 3 dígitos que aparece en Local Cast en tu móvil para conectar este navegador.',
        pinLabel: 'PIN de 3 dígitos',
        deviceLabel: 'Nombre del dispositivo',
        submit: 'Conectar navegador',
        submitting: 'Conectando…',
        footnote: 'Solo red Wi-Fi local · Sin internet',
        errIncomplete: 'Introduce los 3 dígitos del PIN.',
        errRateLimit: 'Demasiados intentos. Espera un minuto y vuelve a intentarlo.',
        errInvalid: 'PIN incorrecto. Comprueba el código en tu móvil.',
        errNetwork: 'No se pudo conectar con el móvil en esta red Wi-Fi.',
        errRevoked: 'La conexión se cerró desde la app móvil.',
        errExpired: 'La sesión caducó o fue revocada. Introduce el PIN actual.',
        errEnded: 'Sesión finalizada. Introduce el PIN actual para reconectar.'
      }
    : {
        title: 'Enter pairing PIN',
        desc: 'Type the 3-digit code shown in Local Cast on your phone to connect this browser.',
        pinLabel: '3-digit PIN',
        deviceLabel: 'Device name',
        submit: 'Connect browser',
        submitting: 'Connecting…',
        footnote: 'Local Wi-Fi only · No internet required',
        errIncomplete: 'Enter all 3 digits of the PIN.',
        errRateLimit: 'Too many attempts. Wait a minute and try again.',
        errInvalid: 'Invalid PIN. Check the code on your phone.',
        errNetwork: 'Could not reach the mobile device on this Wi-Fi network.',
        errRevoked: 'Connection was disconnected from the mobile app.',
        errExpired: 'Pairing session expired or was revoked. Enter the current PIN.',
        errEnded: 'Session ended. Enter the current PIN to reconnect.'
      };

  $('pairTitle').textContent = pairI18n.title;
  $('pairDesc').textContent = pairI18n.desc;
  $('pinLabel').textContent = pairI18n.pinLabel;
  $('deviceLabel').textContent = pairI18n.deviceLabel;
  $('pairSubmitLabel').textContent = pairI18n.submit;
  $('pairFootnote').textContent = pairI18n.footnote;

  const pinCells = [$('pinDigit0'), $('pinDigit1'), $('pinDigit2')];
  const pinCellsWrap = $('pinCells');

  function getPinValue() {
    return pinCells.map((el) => el.value).join('');
  }

  function clearPinCells() {
    pinCells.forEach((el) => {
      el.value = '';
      el.classList.remove('filled');
    });
  }

  function setPairError(msg = '', shake = false) {
    const hasErr = !!msg;
    $('pairError').textContent = msg;
    $('pairErrorBox').classList.toggle('hidden', !hasErr);
    pinCellsWrap.classList.toggle('invalid', hasErr && shake);
    if (shake) {
      pinCellsWrap.classList.remove('shake');
      void pinCellsWrap.offsetWidth;
      pinCellsWrap.classList.add('shake');
    }
  }

  function fillPinFromString(raw, startIdx = 0) {
    const digits = String(raw || '').replace(/\D/g, '').slice(0, 3);
    if (!digits) return;
    setPairError('');
    if (digits.length > 1) {
      for (let i = 0; i < 3; i++) {
        pinCells[i].value = digits[i] || '';
        pinCells[i].classList.toggle('filled', !!pinCells[i].value);
      }
      const nextFocus = Math.min(digits.length, 2);
      pinCells[nextFocus].focus();
      return;
    }
    pinCells[startIdx].value = digits[0];
    pinCells[startIdx].classList.add('filled');
    if (startIdx < 2) {
      pinCells[startIdx + 1].focus();
    }
  }

  pinCells.forEach((cell, idx) => {
    cell.addEventListener('focus', () => cell.select());
    cell.addEventListener('input', () => {
      const digits = cell.value.replace(/\D/g, '');
      setPairError('');
      if (!digits) {
        cell.value = '';
        cell.classList.remove('filled');
        return;
      }
      fillPinFromString(digits, idx);
    });
    cell.addEventListener('keydown', (e) => {
      if (e.key === 'Backspace') {
        setPairError('');
        if (cell.value) {
          cell.value = '';
          cell.classList.remove('filled');
          e.preventDefault();
        } else if (idx > 0) {
          pinCells[idx - 1].value = '';
          pinCells[idx - 1].classList.remove('filled');
          pinCells[idx - 1].focus();
          e.preventDefault();
        }
      } else if (e.key === 'ArrowLeft' && idx > 0) {
        e.preventDefault();
        pinCells[idx - 1].focus();
      } else if (e.key === 'ArrowRight' && idx < 2) {
        e.preventDefault();
        pinCells[idx + 1].focus();
      }
    });
    cell.addEventListener('paste', (e) => {
      const text = (e.clipboardData || window.clipboardData)?.getData('text') || '';
      const digits = text.replace(/\D/g, '');
      if (digits) {
        e.preventDefault();
        fillPinFromString(digits, 0);
      }
    });
  });

  function showPairScreen(errMsg = '') {
    latestState = null;
    pomoTargetEndPerf = null;
    unbStartPerf = null;
    lastAnchorKey = '';
    clearTimeout(dialTickTimer);
    dialTickTimer = null;
    stopCompletionAlarm(false);
    if (window.LocalCastYouTube) window.LocalCastYouTube.onDisconnect();
    $('appView').classList.add('hidden');
    $('activityModal').classList.add('hidden');
    $('settingsModal').classList.add('hidden');
    $('unboundedCancelModal').classList.add('hidden');
    $('pairView').classList.remove('hidden');
    setPairError(errMsg);
    setTimeout(() => pinCells[0]?.focus(), 40);
  }

  function showControllerScreen() {
    $('pairView').classList.add('hidden');
    $('appView').classList.remove('hidden');
  }

  $('pairForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    ensureAudioContext();

    const pin = getPinValue().trim();
    const deviceName = $('deviceInput').value.trim() || 'Web Browser';
    if (pin.length !== 3) {
      setPairError(pairI18n.errIncomplete, true);
      const firstEmpty = pinCells.findIndex((c) => !c.value);
      pinCells[firstEmpty >= 0 ? firstEmpty : 0].focus();
      return;
    }
    $('pairSubmitBtn').disabled = true;
    $('pairSpinner').classList.remove('hidden');
    $('pairSubmitLabel').textContent = pairI18n.submitting;
    setPairError('');
    try {
      const res = await fetch('/api/pair', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pin, deviceName })
      });
      const body = await res.json().catch(() => ({}));
      if (!res.ok) {
        if (res.status === 429) {
          setPairError(pairI18n.errRateLimit, true);
        } else {
          setPairError(pairI18n.errInvalid, true);
          clearPinCells();
          pinCells[0].focus();
        }
        return;
      }
      localStorage.setItem(DEVICE_KEY, deviceName);
      token = body.token;
      sessionStorage.setItem(TOKEN_KEY, token);
      clearPinCells();
      showControllerScreen();
      connectWebSocket();
    } catch (_) {
      setPairError(pairI18n.errNetwork);
    } finally {
      $('pairSubmitBtn').disabled = false;
      $('pairSpinner').classList.add('hidden');
      $('pairSubmitLabel').textContent = pairI18n.submit;
    }
  });

  function cleanupSocket() {
    clearInterval(pingTimer);
    pingTimer = null;
    if (ws) {
      ws.onopen = null;
      ws.onmessage = null;
      ws.onclose = null;
      ws.onerror = null;
      try { ws.close(); } catch (_) {}
      ws = null;
    }
  }

  function scheduleReconnect() {
    clearTimeout(reconnectTimer);
    if (!token) return;
    const labels = latestState?.strings;
    setConnStatus('warn', labels?.reconnecting || 'Reconnecting…');
    reconnectTimer = setTimeout(() => {
      reconnectDelay = Math.min(reconnectDelay * 1.6, 5000);
      connectWebSocket();
    }, reconnectDelay);
  }

  function connectWebSocket() {
    cleanupSocket();
    if (!token) {
      showPairScreen();
      return;
    }
    const proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
    const url = proto + '//' + location.host + '/ws?token=' + encodeURIComponent(token);
    try {
      ws = new WebSocket(url);
    } catch (_) {
      scheduleReconnect();
      return;
    }

    ws.onopen = () => {
      reconnectDelay = 600;
      lastServerMsgPerf = performance.now();
      const labels = latestState?.strings;
      setConnStatus('ok', labels?.connected || 'Connected');
      pingTimer = setInterval(() => {
        if (ws && ws.readyState === WebSocket.OPEN) {
          if (performance.now() - lastServerMsgPerf > 18000) {
            cleanupSocket();
            connectWebSocket();
            return;
          }
          ws.send(JSON.stringify({ type: 'ping' }));
        }
      }, 6000);
    };

    ws.onmessage = (ev) => {
      lastServerMsgPerf = performance.now();
      let msg;
      try { msg = JSON.parse(ev.data); } catch (_) { return; }
      if (msg.type === 'revoked') {
        token = '';
        sessionStorage.removeItem(TOKEN_KEY);
        cleanupSocket();
        showPairScreen(pairI18n.errRevoked);
        return;
      }
      if (msg.type === 'phase_completed') {
        handlePhaseCompletedEvent(msg);
        return;
      }
      if (msg.type === 'toast' && msg.message) {
        showToast(msg.message, !!msg.isError);
        return;
      }
      if (msg.type === 'state' && msg.data) {
        if (!latestState || msg.data.seq >= latestState.seq) {
          const nowPerf = performance.now();
          const next = msg.data;
          syncMonotonicTimerAnchors(next, nowPerf);
          latestState = next;
          renderFullState();
          scheduleNextDialTick();
        }
      }
    };

    ws.onclose = (ev) => {
      cleanupSocket();
      if (ev.code === 4001) {
        token = '';
        sessionStorage.removeItem(TOKEN_KEY);
        showPairScreen(pairI18n.errExpired);
        return;
      }
      scheduleReconnect();
    };

    ws.onerror = () => {};
  }

  async function verifySessionOrShowPair() {
    if (!token) return;
    try {
      const res = await fetch('/ws?token=' + encodeURIComponent(token));
      if (res.status === 401) {
        token = '';
        sessionStorage.removeItem(TOKEN_KEY);
        clearTimeout(reconnectTimer);
        cleanupSocket();
        showPairScreen(pairI18n.errEnded);
      }
    } catch (_) {}
  }

  function sendCommand(action, payload = {}) {
    ensureAudioContext();
    if (!ws || ws.readyState !== WebSocket.OPEN) {
      showToast(latestState?.strings?.reconnecting || 'Reconnecting…', true);
      verifySessionOrShowPair();
      return;
    }
    ws.send(JSON.stringify({ type: 'command', action, payload }));
  }

  function syncMonotonicTimerAnchors(next, nowPerf) {
    const p = next.pomodoro || {};
    const u = next.unbounded || {};
    const anchorKey = [
      next.mode,
      p.phase,
      p.status,
      p.totalSeconds,
      p.currentCycle,
      u.isRunning ? '1' : '0'
    ].join('|');

    const incomingRemMs = typeof p.remainingMs === 'number'
      ? Math.max(0, p.remainingMs)
      : Math.max(0, (p.remainingSeconds || 0) * 1000);
    if (p.status === 'running') {
      const candidateEndPerf = nowPerf + incomingRemMs;
      const isFreshFullDuration = incomingRemMs >= ((p.totalSeconds || 0) * 1000 - 80);
      // Ignore sub-350ms Wi-Fi packet jitter so 1.000s tick boundaries stay phase-locked
      if (
        pomoTargetEndPerf === null ||
        anchorKey !== lastAnchorKey ||
        isFreshFullDuration ||
        Math.abs(candidateEndPerf - pomoTargetEndPerf) >= 350
      ) {
        pomoTargetEndPerf = candidateEndPerf;
      }
    } else {
      pomoTargetEndPerf = null;
    }

    const incomingElapMs = typeof u.elapsedMs === 'number'
      ? Math.max(0, u.elapsedMs)
      : Math.max(0, (u.elapsedSeconds || 0) * 1000);
    if (u.isRunning) {
      const candidateStartPerf = nowPerf - incomingElapMs;
      if (
        unbStartPerf === null ||
        anchorKey !== lastAnchorKey ||
        incomingElapMs < 80 ||
        Math.abs(candidateStartPerf - unbStartPerf) >= 350
      ) {
        unbStartPerf = candidateStartPerf;
      }
    } else {
      unbStartPerf = null;
    }

    lastAnchorKey = anchorKey;
  }

  function computeLiveMilliseconds() {
    if (!latestState) return 0;
    const nowPerf = performance.now();
    if (latestState.mode === 'pomodoro') {
      const p = latestState.pomodoro;
      if (p.status === 'running' && pomoTargetEndPerf !== null) {
        return Math.max(0, pomoTargetEndPerf - nowPerf);
      }
      return typeof p.remainingMs === 'number'
        ? Math.max(0, p.remainingMs)
        : Math.max(0, (p.remainingSeconds || 0) * 1000);
    } else {
      const u = latestState.unbounded;
      if (u.isRunning && unbStartPerf !== null) {
        return Math.max(0, nowPerf - unbStartPerf);
      }
      return typeof u.elapsedMs === 'number'
        ? Math.max(0, u.elapsedMs)
        : Math.max(0, (u.elapsedSeconds || 0) * 1000);
    }
  }

  function computeLiveSeconds() {
    if (!latestState) return 0;
    const ms = computeLiveMilliseconds();
    if (latestState.mode === 'pomodoro') {
      if (latestState.pomodoro.status === 'running') {
        return ms <= 0 ? 0 : Math.floor((ms + 999) / 1000);
      }
      return latestState.pomodoro.remainingSeconds;
    } else {
      if (latestState.unbounded.isRunning) {
        return Math.floor(ms / 1000);
      }
      return latestState.unbounded.elapsedSeconds;
    }
  }

  function scheduleNextDialTick() {
    clearTimeout(dialTickTimer);
    dialTickTimer = null;
    if (!latestState) return;

    const nowPerf = performance.now();
    if (latestState.mode === 'pomodoro') {
      if (latestState.pomodoro.status !== 'running' || pomoTargetEndPerf === null) {
        const nowWallMs = Date.now();
        const msToNextMinute = 60000 - (nowWallMs % 60000) + 25;
        dialTickTimer = setTimeout(() => {
          renderDialOnly();
          scheduleNextDialTick();
        }, Math.min(60050, Math.max(250, msToNextMinute)));
        return;
      }
      const remMs = Math.max(0, pomoTargetEndPerf - nowPerf);
      if (remMs <= 0) return;
      const displayedSec = Math.floor((remMs + 999) / 1000);
      const nextBoundaryRemMs = Math.max(0, (displayedSec - 1) * 1000);
      const delayMs = Math.min(1050, Math.max(16, Math.round(remMs - nextBoundaryRemMs + 12)));
      dialTickTimer = setTimeout(() => {
        renderDialOnly();
        scheduleNextDialTick();
      }, delayMs);
    } else {
      if (!latestState.unbounded.isRunning || unbStartPerf === null) {
        return;
      }
      const elapMs = Math.max(0, nowPerf - unbStartPerf);
      const displayedSec = Math.floor(elapMs / 1000);
      const nextBoundaryElapMs = (displayedSec + 1) * 1000;
      const delayMs = Math.min(1050, Math.max(16, Math.round(nextBoundaryElapMs - elapMs + 12)));
      dialTickTimer = setTimeout(() => {
        renderDialOnly();
        scheduleNextDialTick();
      }, delayMs);
    }
  }

  function formatEstClockTime(epochMs, use24Hour, locale) {
    const dt = new Date(epochMs);
    if (use24Hour !== false) {
      const hh = String(dt.getHours()).padStart(2, '0');
      const mm = String(dt.getMinutes()).padStart(2, '0');
      return hh + ':' + mm;
    }
    try {
      return dt.toLocaleTimeString(locale || undefined, {
        hour: 'numeric',
        minute: '2-digit',
        hour12: true
      });
    } catch (_) {
      const h24 = dt.getHours();
      const h12 = h24 % 12 === 0 ? 12 : h24 % 12;
      const mm = String(dt.getMinutes()).padStart(2, '0');
      return h12 + ':' + mm + (h24 < 12 ? ' AM' : ' PM');
    }
  }

  function setPillContent(el, iconSvg, text) {
    el.innerHTML = iconSvg;
    const span = document.createElement('span');
    span.textContent = text;
    el.appendChild(span);
  }

  const FLAG_ICON_SVG = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg>';
  const CLOCK_ICON_SVG = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15 14"/></svg>';

  function updateEstFinishPill(liveMs) {
    const el = $('estFinishPill');
    if (!el || !latestState) return;
    const s = latestState;
    const str = s.strings || {};
    const use24 = s.settings ? s.settings.use24HourFormat !== false : true;
    const loc = s.settings ? s.settings.locale : undefined;

    if (s.mode === 'unbounded' && s.unbounded) {
      const u = s.unbounded;
      const hasStarted = !!(u.isRunning || liveMs > 0);
      let label;
      if (hasStarted) {
        const startEpochMs =
          (typeof u.startedAtEpochMs === 'number' && u.startedAtEpochMs > 0)
            ? u.startedAtEpochMs
            : (Date.now() - Math.max(0, liveMs));
        const formatted = formatEstClockTime(startEpochMs, use24, loc);
        const tpl = str.unboundedStartedAt || 'Started at {time}';
        label = tpl.replace('{time}', formatted);
      } else {
        label = str.unboundedNotStarted || 'Not started yet';
      }
      setPillContent(el, CLOCK_ICON_SVG, label);
      if (u.isRunning) {
        el.style.background = 'var(--info-solid)';
        el.style.color = '#FFFFFF';
        el.style.borderColor = 'var(--info-solid)';
      } else {
        el.style.background = '';
        el.style.color = '';
        el.style.borderColor = '';
      }
      el.classList.remove('hidden');
      return;
    }

    if (s.mode !== 'pomodoro' || !s.pomodoro) {
      el.classList.add('hidden');
      return;
    }
    const p = s.pomodoro;
    const targetEpochMs = Date.now() + Math.max(0, liveMs);
    const formatted = formatEstClockTime(targetEpochMs, use24, loc);
    let tpl = str.estFinishRunning || 'Est. finish {time}';
    if (p.status === 'paused') {
      tpl = str.estFinishPaused || tpl;
    } else if (p.status !== 'running') {
      tpl = str.estFinishIdle || tpl;
    }
    setPillContent(el, FLAG_ICON_SVG, tpl.replace('{time}', formatted));
    if (p.status === 'running') {
      el.style.background = p.phaseColor;
      el.style.color = '#FFFFFF';
      el.style.borderColor = p.phaseColor;
    } else {
      el.style.background = '';
      el.style.color = '';
      el.style.borderColor = '';
    }
    el.classList.remove('hidden');
  }

  function renderDialOnly() {
    if (!latestState) return;
    const s = latestState;
    const str = s.strings;
    const liveMs = computeLiveMilliseconds();
    const liveSec = computeLiveSeconds();
    $('dialTime').textContent = formatMMSS(liveSec);
    if (!$('unboundedCancelModal').classList.contains('hidden')) {
      syncSessionCancelModal(liveSec);
    }
    refreshDocumentTitle(liveSec);
    updateEstFinishPill(liveMs);

    if (s.mode === 'pomodoro') {
      const totalMs = Math.max(1000, s.pomodoro.totalSeconds * 1000);
      const frac = Math.min(1, Math.max(0, liveMs / totalMs));
      $('dialProg').style.strokeDashoffset = String(CIRCUMFERENCE * (1 - frac));
    } else {
      const unitMs = Math.max(60000, (s.settings.focusMinutes || 25) * 60000);
      const pomos = Math.round(liveMs / unitMs);
      const frac = liveMs > 0 ? ((liveMs % unitMs) / unitMs) : 1;
      $('dialProg').style.strokeDashoffset = String(CIRCUMFERENCE * (1 - frac));
      $('dialSub').textContent = str.pomosEach
        .replace('{count}', String(pomos))
        .replace('{minutes}', String(s.settings.focusMinutes));
    }
  }

  function renderFullState() {
    if (!latestState) return;
    const s = latestState;
    const str = s.strings;

    document.documentElement.setAttribute('data-theme', s.isDark ? 'dark' : 'light');
    if (ws && ws.readyState === WebSocket.OPEN) {
      setConnStatus('ok', str.connected);
    }

    $('lblModePomodoro').textContent = str.modePomodoro;
    $('lblModeUnbounded').textContent = str.modeUnbounded;
    $('segPomodoro').classList.toggle('active', s.mode === 'pomodoro');
    $('segUnbounded').classList.toggle('active', s.mode === 'unbounded');

    $('lblReset').textContent = str.reset;
    $('changeActivityBtn').textContent = str.change;
    $('actModalTitle').textContent = str.selectActivity;
    $('qsModalTitle').textContent = str.quickSettings;

    if (s.mode === 'pomodoro') {
      const p = s.pomodoro;
      const accent = p.phaseColor;
      $('dialProg').style.stroke = accent;
      $('dialSub').textContent = p.cycleSubtitle;

      const row = $('cyclesRow');
      row.classList.remove('hidden');
      row.innerHTML = '';
      for (let i = 0; i < p.cyclesBeforeLongBreak; i++) {
        const dot = document.createElement('span');
        dot.className = 'cycle-pill';
        let done = false, curr = false;
        if (p.phase === 'longBreak') {
          done = true;
        } else if (p.phase === 'shortBreak') {
          done = i <= p.currentCycle - 1;
        } else {
          done = i < p.currentCycle - 1;
          curr = i === p.currentCycle - 1;
        }
        if (curr) dot.classList.add('curr');
        else if (done) dot.classList.add('done');
        row.appendChild(dot);
      }

      const pBtn = $('primaryActionBtn');
      pBtn.style.background = accent;
      pBtn.textContent = (p.status === 'running' ? '⏸ ' : '▶ ') + p.primaryActionLabel;

      const secBtn = $('secondaryActionBtn');
      secBtn.style.color = p.phase === 'focus' ? 'var(--teal)' : 'var(--primary)';
      $('lblSecondary').textContent = p.skipActionLabel;

      $('cancelPomodoroBtn').classList.remove('hidden');
      $('lblCancelPomodoro').textContent = str.finishAndReset;
    } else {
      const u = s.unbounded;
      $('dialProg').style.stroke = 'var(--info-solid)';
      $('cyclesRow').classList.add('hidden');

      const pBtn = $('primaryActionBtn');
      pBtn.style.background = 'var(--info-solid)';
      pBtn.textContent = (u.isRunning ? '⏸ ' : '▶ ') + u.primaryActionLabel;

      const secBtn = $('secondaryActionBtn');
      secBtn.style.color = 'var(--success)';
      $('lblSecondary').textContent = str.saveSession;

      $('cancelPomodoroBtn').classList.remove('hidden');
      $('lblCancelPomodoro').textContent = str.finishAndReset;
    }

    renderDialOnly();

    const sub = s.activeSubject;
    const evt = s.activeEvent;
    if (sub) {
      $('subName').textContent = sub.name;
      $('subBadge').style.background = sub.bgTint;
      $('subBadge').style.color = sub.color;
      $('subBadge').textContent = (sub.name || 'S').trim().charAt(0).toUpperCase();
      if (sub.code) {
        $('subCode').textContent = sub.code;
        $('subCode').classList.remove('hidden');
      } else {
        $('subCode').classList.add('hidden');
      }
    } else {
      $('subName').textContent = str.generalFree;
      $('subBadge').style.background = 'var(--primary-bg)';
      $('subBadge').style.color = 'var(--primary)';
      $('subBadge').textContent = '📚';
      $('subCode').classList.add('hidden');
    }

    if (evt) {
      $('eventBlock').classList.remove('hidden');
      $('eventEmpty').classList.add('hidden');
      $('evtChip').textContent = evt.typeLabel;
      $('evtChip').style.background = evt.typeBgColor;
      $('evtChip').style.color = evt.typeColor;
      $('evtProg').textContent = evt.progressLabel;
      $('evtTitle').textContent = evt.title;
      $('evtDue').textContent = evt.dueLabel;
    } else {
      $('eventBlock').classList.add('hidden');
      $('eventEmpty').classList.remove('hidden');
      $('eventEmpty').textContent = str.noSpecificTask;
    }

    if (!$('activityModal').classList.contains('hidden')) {
      renderActivityModalList();
    }
    if (!$('settingsModal').classList.contains('hidden')) {
      renderQuickSettingsBody();
    }
    if (window.LocalCastYouTube) {
      window.LocalCastYouTube.onTimerState(latestState);
    }
  }

  function renderActivityModalList() {
    if (!latestState) return;
    const s = latestState;
    const str = s.strings;
    const container = $('activityList');
    container.innerHTML = '';

    const activeSubId = s.activeSubject ? s.activeSubject.id : null;
    const activeEvtId = s.activeEvent ? s.activeEvent.id : null;

    const freeGroup = document.createElement('div');
    freeGroup.className = 'opt-group';
    const freeBtn = document.createElement('button');
    freeBtn.type = 'button';
    freeBtn.className = 'opt-item' + (activeSubId === null ? ' selected' : '');
    const freeLeft = document.createElement('div');
    freeLeft.className = 'opt-left';
    const freeDot = document.createElement('span');
    freeDot.className = 'opt-dot';
    freeDot.style.background = 'var(--primary)';
    const freeTexts = document.createElement('div');
    freeTexts.className = 'opt-texts';
    const freeName = document.createElement('div');
    freeName.className = 'opt-name';
    freeName.textContent = str.generalFree;
    freeTexts.appendChild(freeName);
    freeLeft.appendChild(freeDot);
    freeLeft.appendChild(freeTexts);
    freeBtn.appendChild(freeLeft);
    if (activeSubId === null) {
      const ck = document.createElement('span');
      ck.className = 'check-mark';
      ck.textContent = '✓';
      freeBtn.appendChild(ck);
    }
    freeBtn.onclick = () => {
      sendCommand('select_activity', { subjectId: null, eventId: null });
      $('activityModal').classList.add('hidden');
    };
    freeGroup.appendChild(freeBtn);
    container.appendChild(freeGroup);

    for (const sub of s.catalog) {
      const grp = document.createElement('div');
      grp.className = 'opt-group';

      const subOnlySelected = activeSubId === sub.id && activeEvtId === null;
      const subBtn = document.createElement('button');
      subBtn.type = 'button';
      subBtn.className = 'opt-item' + (subOnlySelected ? ' selected' : '');
      const sLeft = document.createElement('div');
      sLeft.className = 'opt-left';
      const sDot = document.createElement('span');
      sDot.className = 'opt-dot';
      sDot.style.background = sub.color;
      const sTexts = document.createElement('div');
      sTexts.className = 'opt-texts';
      const sName = document.createElement('div');
      sName.className = 'opt-name';
      sName.textContent = sub.name;
      const sSub = document.createElement('div');
      sSub.className = 'opt-sub';
      sSub.textContent = str.generalSubjectOnly;
      sTexts.appendChild(sName);
      sTexts.appendChild(sSub);
      sLeft.appendChild(sDot);
      sLeft.appendChild(sTexts);
      subBtn.appendChild(sLeft);
      if (subOnlySelected) {
        const ck = document.createElement('span');
        ck.className = 'check-mark';
        ck.textContent = '✓';
        subBtn.appendChild(ck);
      }
      subBtn.onclick = () => {
        sendCommand('select_activity', { subjectId: sub.id, eventId: null });
        $('activityModal').classList.add('hidden');
      };
      grp.appendChild(subBtn);

      for (const evt of sub.events) {
        const evtSelected = activeSubId === sub.id && activeEvtId === evt.id;
        const eBtn = document.createElement('button');
        eBtn.type = 'button';
        eBtn.className = 'opt-item' + (evtSelected ? ' selected' : '');
        const eLeft = document.createElement('div');
        eLeft.className = 'opt-left';
        const spacer = document.createElement('span');
        spacer.style.width = '10px';
        const eTexts = document.createElement('div');
        eTexts.className = 'opt-texts';
        const eName = document.createElement('div');
        eName.className = 'opt-name';
        eName.textContent = evt.title;
        const eSub = document.createElement('div');
        eSub.className = 'opt-sub';
        eSub.textContent = evt.typeLabel + ' · ' + evt.dueLabel;
        eTexts.appendChild(eName);
        eTexts.appendChild(eSub);
        eLeft.appendChild(spacer);
        eLeft.appendChild(eTexts);
        eBtn.appendChild(eLeft);
        if (evtSelected) {
          const ck = document.createElement('span');
          ck.className = 'check-mark';
          ck.textContent = '✓';
          eBtn.appendChild(ck);
        }
        eBtn.onclick = () => {
          sendCommand('select_activity', { subjectId: sub.id, eventId: evt.id });
          $('activityModal').classList.add('hidden');
        };
        grp.appendChild(eBtn);
      }
      container.appendChild(grp);
    }
  }

  function renderQuickSettingsBody() {
    if (!latestState) return;
    const st = latestState.settings;
    const str = latestState.strings;
    const body = $('qsBody');
    body.innerHTML = '';

    const rows = [
      { label: str.qsFocus, val: st.focusMinutes + ' m', dec: () => sendCommand('update_settings', { focusMinutes: Math.max(5, st.focusMinutes - 5) }), inc: () => sendCommand('update_settings', { focusMinutes: Math.min(180, st.focusMinutes + 5) }) },
      { label: str.qsShortBreak, val: st.shortBreakMinutes + ' m', dec: () => sendCommand('update_settings', { shortBreakMinutes: Math.max(1, st.shortBreakMinutes - 1) }), inc: () => sendCommand('update_settings', { shortBreakMinutes: Math.min(60, st.shortBreakMinutes + 1) }) },
      { label: str.qsLongBreak, val: st.longBreakMinutes + ' m', dec: () => sendCommand('update_settings', { longBreakMinutes: Math.max(5, st.longBreakMinutes - 5) }), inc: () => sendCommand('update_settings', { longBreakMinutes: Math.min(120, st.longBreakMinutes + 5) }) },
      { label: str.qsCycles, val: String(st.cyclesBeforeLongBreak), dec: () => sendCommand('update_settings', { cyclesBeforeLongBreak: Math.max(1, st.cyclesBeforeLongBreak - 1) }), inc: () => sendCommand('update_settings', { cyclesBeforeLongBreak: Math.min(16, st.cyclesBeforeLongBreak + 1) }) }
    ];

    for (const r of rows) {
      const div = document.createElement('div');
      div.className = 'qs-row';
      const lbl = document.createElement('span');
      lbl.className = 'qs-label';
      lbl.textContent = r.label;
      const step = document.createElement('div');
      step.className = 'stepper';
      const bMinus = document.createElement('button');
      bMinus.type = 'button';
      bMinus.className = 'step-btn';
      bMinus.textContent = '−';
      bMinus.onclick = r.dec;
      const val = document.createElement('span');
      val.className = 'step-val';
      val.textContent = r.val;
      const bPlus = document.createElement('button');
      bPlus.type = 'button';
      bPlus.className = 'step-btn';
      bPlus.textContent = '+';
      bPlus.onclick = r.inc;
      step.appendChild(bMinus);
      step.appendChild(val);
      step.appendChild(bPlus);
      div.appendChild(lbl);
      div.appendChild(step);
      body.appendChild(div);
    }

    const divider = document.createElement('div');
    divider.className = 'divider';
    divider.style.margin = '4px 0';
    body.appendChild(divider);

    const dynRow = document.createElement('div');
    dynRow.className = 'qs-row';
    const dynTexts = document.createElement('div');
    dynTexts.className = 'qs-texts';
    const dynTitle = document.createElement('span');
    dynTitle.className = 'qs-label';
    dynTitle.textContent = str.qsDynamicTabTitle || 'Dynamic browser tab title';
    const dynSub = document.createElement('span');
    dynSub.className = 'qs-sub';
    dynSub.textContent = str.qsDynamicTabSub || 'Show current time and session type in the browser tab';
    dynTexts.appendChild(dynTitle);
    dynTexts.appendChild(dynSub);

    const sw = document.createElement('button');
    sw.type = 'button';
    sw.setAttribute('role', 'switch');
    sw.setAttribute('aria-checked', String(dynamicTabTitle));
    sw.className = 'qs-switch' + (dynamicTabTitle ? ' on' : '');
    const thumb = document.createElement('span');
    thumb.className = 'qs-switch-thumb';
    sw.appendChild(thumb);
    sw.onclick = () => {
      dynamicTabTitle = !dynamicTabTitle;
      localStorage.setItem(DYN_TITLE_KEY, dynamicTabTitle ? 'true' : 'false');
      sw.classList.toggle('on', dynamicTabTitle);
      sw.setAttribute('aria-checked', String(dynamicTabTitle));
      refreshDocumentTitle();
    };

    dynRow.appendChild(dynTexts);
    dynRow.appendChild(sw);
    body.appendChild(dynRow);
  }

  // Controls
  $('segPomodoro').onclick = () => sendCommand('set_mode', { mode: 'pomodoro' });
  $('segUnbounded').onclick = () => sendCommand('set_mode', { mode: 'unbounded' });

  $('primaryActionBtn').onclick = () => {
    stopCompletionAlarm(true);
    if (!latestState) return;
    if (latestState.mode === 'pomodoro') {
      if (latestState.pomodoro.status === 'running') {
        sendCommand('pause_pomodoro');
      } else {
        sendCommand('start_or_resume_pomodoro');
      }
    } else {
      if (latestState.unbounded.isRunning) {
        sendCommand('pause_unbounded');
      } else {
        sendCommand('start_or_resume_unbounded');
      }
    }
  };

  $('resetBtn').onclick = () => {
    stopCompletionAlarm(true);
    if (!latestState) return;
    sendCommand(latestState.mode === 'pomodoro' ? 'reset_pomodoro' : 'reset_unbounded');
  };

  $('secondaryActionBtn').onclick = () => {
    stopCompletionAlarm(true);
    if (!latestState) return;
    if (latestState.mode === 'pomodoro') {
      sendCommand('skip_pomodoro_phase');
    } else {
      sendCommand('save_unbounded');
    }
  };

  function syncSessionCancelModal(liveSecOverride) {
    if (!latestState) return;
    const s = latestState;
    const str = s.strings || {};
    const isPomo = s.mode === 'pomodoro';
    const liveVal = typeof liveSecOverride === 'number' ? liveSecOverride : computeLiveSeconds();

    let elapsed = 0;
    let breakRem = 0;
    let isBreak = false;
    if (isPomo) {
      const p = s.pomodoro || {};
      isBreak = p.phase !== 'focus';
      if (isBreak) {
        breakRem = Math.max(0, liveVal);
        elapsed = Math.max(0, (p.totalSeconds || 0) - liveVal);
      } else {
        const segStart = typeof p.segmentStartRemainingSeconds === 'number'
          ? p.segmentStartRemainingSeconds
          : (p.totalSeconds || 0);
        elapsed = Math.max(0, segStart - liveVal);
      }
    } else {
      elapsed = liveVal;
    }

    const canSave = !isBreak && elapsed >= 60;
    $('unbCancelTitle').textContent = isBreak
      ? (str.breakFinishTitle || 'End break and exit?')
      : (isPomo
          ? (str.pomodoroFinishTitle || 'Finish study session?')
          : (str.unboundedFinishTitle || 'Finish unbounded session?'));
    $('unbCancelBody').textContent = isBreak
      ? (str.pomodoroFinishBodyBreak || 'You are currently on a break. Ending now will stop the break and prepare your next focus cycle.')
      : (canSave
          ? (str.unboundedFinishBodySaveable || 'Choose whether to save your elapsed study time or discard this session.')
          : (str.unboundedFinishBodyUnderMin || 'Sessions shorter than 1 minute cannot be saved. You can discard this session or continue studying.'));
    const targetName = isBreak
      ? (s.pomodoro?.pillLabel || 'Break')
      : (s.activeEvent
          ? s.activeEvent.title
          : (s.activeSubject ? s.activeSubject.name : (str.generalFree || 'Free session')));
    $('unbCancelTarget').textContent = targetName;
    if (isBreak) {
      const tmpl = str.breakRemainingTemplate || '{time} left';
      $('unbCancelTime').textContent = tmpl.replace('{time}', formatMMSS(breakRem));
    } else {
      $('unbCancelTime').textContent = formatMMSS(elapsed);
    }
    $('lblUnbSaveExit').textContent = str.unboundedSaveAndExit || 'Save and exit';
    $('lblUnbDiscard').textContent = isBreak
      ? (str.breakEndAndExit || 'End break and exit')
      : (str.unboundedDiscard || 'Discard session');
    $('lblUnbContinue').textContent = isBreak
      ? (str.breakContinue || 'Continue break')
      : (str.continueSession || 'Continue session');
    $('unbSaveExitBtn').classList.toggle('hidden', !canSave);
  }

  $('cancelPomodoroBtn').onclick = () => {
    stopCompletionAlarm(true);
    if (!latestState) return;
    const sec = computeLiveSeconds();
    if (latestState.mode === 'pomodoro') {
      const p = latestState.pomodoro || {};
      const isBreak = p.phase !== 'focus';
      const segStart = typeof p.segmentStartRemainingSeconds === 'number'
        ? p.segmentStartRemainingSeconds
        : (p.totalSeconds || 0);
      const elapsed = isBreak
        ? Math.max(0, (p.totalSeconds || 0) - sec)
        : Math.max(0, segStart - sec);
      if ((!isBreak && (p.status === 'idle' || elapsed < 10)) ||
          (isBreak && p.status === 'idle' && elapsed === 0)) {
        sendCommand('cancel_pomodoro', { save: false });
        return;
      }
      syncSessionCancelModal(sec);
      $('unboundedCancelModal').classList.remove('hidden');
      return;
    }
    if (sec < 10) {
      sendCommand('cancel_unbounded', { save: false });
      return;
    }
    syncSessionCancelModal(sec);
    $('unboundedCancelModal').classList.remove('hidden');
  };

  $('unbSaveExitBtn').onclick = () => {
    $('unboundedCancelModal').classList.add('hidden');
    if (!latestState) return;
    sendCommand(
      latestState.mode === 'pomodoro' ? 'cancel_pomodoro' : 'cancel_unbounded',
      { save: true }
    );
  };
  $('unbDiscardBtn').onclick = () => {
    $('unboundedCancelModal').classList.add('hidden');
    if (!latestState) return;
    sendCommand(
      latestState.mode === 'pomodoro' ? 'cancel_pomodoro' : 'cancel_unbounded',
      { save: false }
    );
  };
  $('unbContinueBtn').onclick = () => $('unboundedCancelModal').classList.add('hidden');
  $('closeUnbCancelModal').onclick = () => $('unboundedCancelModal').classList.add('hidden');
  $('unboundedCancelModal').onclick = (e) => { if (e.target === $('unboundedCancelModal')) $('unboundedCancelModal').classList.add('hidden'); };

  $('changeActivityBtn').onclick = () => {
    renderActivityModalList();
    $('activityModal').classList.remove('hidden');
  };
  $('closeActModal').onclick = () => $('activityModal').classList.add('hidden');
  $('activityModal').onclick = (e) => { if (e.target === $('activityModal')) $('activityModal').classList.add('hidden'); };

  $('openSettingsBtn').onclick = () => {
    renderQuickSettingsBody();
    $('settingsModal').classList.remove('hidden');
  };
  $('closeQsModal').onclick = () => $('settingsModal').classList.add('hidden');
  $('settingsModal').onclick = (e) => { if (e.target === $('settingsModal')) $('settingsModal').classList.add('hidden'); };

  $('disconnectBtn').onclick = () => {
    token = '';
    sessionStorage.removeItem(TOKEN_KEY);
    clearTimeout(reconnectTimer);
    cleanupSocket();
    showPairScreen();
  };

  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') {
      stopTitleFlash();
      if (latestState) {
        renderDialOnly();
        scheduleNextDialTick();
      }
      if (token) {
        if (!ws || ws.readyState !== WebSocket.OPEN) {
          connectWebSocket();
        } else {
          ws.send(JSON.stringify({ type: 'request_sync' }));
        }
      }
    }
  });

  if (token) {
    showControllerScreen();
    connectWebSocket();
    setTimeout(() => {
      if (!latestState) verifySessionOrShowPair();
    }, 1800);
  } else {
    showPairScreen();
  }
})();
</script>
<script src="/youtube.js"></script>
</body>
</html>
''';
