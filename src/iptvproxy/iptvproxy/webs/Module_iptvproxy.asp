<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge" />
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache" />
<meta http-equiv="Expires" content="-1" />
<link rel="shortcut icon" href="/res/icon-iptvproxy.png" />
<link rel="icon" href="/res/icon-iptvproxy.png" />
<title>软件中心 - IPTV Proxy</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="/res/softcenter.css" />
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/res/softcenter.js"></script>
<script type="text/javascript" src="/help.js"></script>
<style type="text/css">
/* ==================== Theme Variables ==================== */
#app {
	--ip-radius: 8px; --ip-radius-sm: 5px; --ip-radius-pill: 999px; --ip-panel-bg: transparent;
	--ip-accent: #4cb5ff; --ip-accent-soft: rgba(37,128,232,.18); --ip-accent-border: rgba(76,181,255,.45);
	--ip-link: #86d0ff; --ip-btn-bg: #1b6f8a; --ip-btn-border: #2992b3; --ip-btn-hover: #2383a1; --ip-btn-text: #fff;
	--ip-surface: rgba(0,0,0,.22); --ip-surface-alt: rgba(0,0,0,.28); --ip-border: rgba(255,255,255,.14);
	--ip-text: #f0f4f8; --ip-muted: #c5d3da; --ip-subtext: #b7c6cf;
	--ip-input-bg: rgba(15,22,26,.68); --ip-input-border: rgba(255,255,255,.2); --ip-input-text: #f8fafc;
	--ip-ok: #77e7a9; --ip-ok-soft: rgba(34,197,94,.16); --ip-warn: #ffd38a; --ip-warn-soft: rgba(240,173,78,.15); --ip-err: #ef4444; --ip-err-soft: rgba(239,68,68,.16);
	--ip-shadow: 0 2px 10px rgba(0,0,0,.18); --ip-modal-bg: #263238; --ip-code-bg: #14191d; --ip-code-text: #d6e4ee; --ip-hero-bg: #20333f; --ip-halo: 77,189,255; --ip-switch-on: #1f8ab0;
}
#app[skin="ROG"] {
	--ip-radius: 0px; --ip-radius-sm: 2px; --ip-radius-pill: 2px; --ip-panel-bg: rgba(18,18,22,.90);
	--ip-accent: #ff3535; --ip-accent-soft: rgba(255,53,53,.12); --ip-accent-border: rgba(255,53,53,.48);
	--ip-link: #ff959f; --ip-btn-bg: #9e1b24; --ip-btn-border: #cf2a36; --ip-btn-hover: #b9202b; --ip-switch-on: #cf0a2c;
	--ip-surface: rgba(255,255,255,.06); --ip-surface-alt: rgba(0,0,0,.36); --ip-border: rgba(255,255,255,.12);
	--ip-text: #f2f2f2; --ip-muted: #c1c1c9; --ip-subtext: #a1a2ae; --ip-input-bg: rgba(12,12,15,.85); --ip-input-border: rgba(255,255,255,.18);
	--ip-ok: #52dfae; --ip-ok-soft: rgba(0,214,143,.15); --ip-shadow: 0 2px 12px rgba(0,0,0,.35);
	--ip-modal-bg: #18181c; --ip-code-bg: #111114; --ip-code-text: #ebebeb; --ip-hero-bg: #19181e; --ip-halo: 255,62,78;
}
#app[skin="TS"], #app[skin="TX"] {
	--ip-radius: 4px; --ip-radius-sm: 3px; --ip-panel-bg: rgba(11,17,20,.91);
	--ip-accent: #2ed9c3; --ip-accent-soft: rgba(46,217,195,.14); --ip-accent-border: rgba(46,217,195,.45);
	--ip-link: #62e4d5; --ip-btn-bg: #158f80; --ip-btn-border: #2ed9c3; --ip-btn-hover: #1ba897; --ip-switch-on: #2ed9c3;
	--ip-surface: rgba(0,0,0,.32); --ip-surface-alt: rgba(0,0,0,.44); --ip-border: rgba(46,217,195,.24);
	--ip-text: #eef6f7; --ip-muted: #b0c7ca; --ip-subtext: #9aafaf; --ip-input-bg: rgba(10,14,18,.82); --ip-input-border: rgba(46,217,195,.30);
	--ip-ok: #56e4b4; --ip-ok-soft: rgba(46,217,195,.16); --ip-shadow: 0 2px 12px rgba(0,0,0,.30);
	--ip-modal-bg: #131a20; --ip-code-bg: #0c1115; --ip-code-text: #e0f5f2; --ip-hero-bg: #0f2022; --ip-halo: 48,219,198;
}
#app[skin="TUF"] {
	--ip-radius: 0px; --ip-radius-sm: 2px; --ip-radius-pill: 2px; --ip-panel-bg: rgba(22,22,24,.92);
	--ip-accent: #ff9e1b; --ip-accent-soft: rgba(255,158,27,.14); --ip-accent-border: rgba(255,158,27,.50);
	--ip-link: #ffbf64; --ip-btn-bg: #a87616; --ip-btn-border: #ff9e1b; --ip-btn-hover: #be861b; --ip-switch-on: #ff9e1b;
	--ip-surface: rgba(84,86,90,.22); --ip-surface-alt: rgba(28,28,29,.86); --ip-border: rgba(255,255,255,.12);
	--ip-text: #ebebeb; --ip-muted: #c6c6cb; --ip-subtext: #aaa9ad; --ip-input-bg: rgba(18,18,20,.90); --ip-input-border: rgba(255,255,255,.18);
	--ip-ok: #6edfc2; --ip-ok-soft: rgba(0,213,255,.14); --ip-shadow: 0 2px 12px rgba(0,0,0,.36);
	--ip-modal-bg: #1c1c1d; --ip-code-bg: #141416; --ip-code-text: #ebebeb; --ip-hero-bg: #1a1918; --ip-halo: 255,165,58;
}
#app.ip-ui-light {
	--ip-accent: #006ce1; --ip-accent-soft: rgba(0,108,225,.10); --ip-accent-border: rgba(0,108,225,.36);
	--ip-link: #0757a6; --ip-btn-bg: #006ce1; --ip-btn-border: #0058b8; --ip-btn-hover: #0058b8; --ip-switch-on: #006ce1;
	--ip-surface: rgba(255,255,255,.96); --ip-surface-alt: #f5f7fa; --ip-border: #dcdcdc;
	--ip-text: #1e293b; --ip-muted: #526273; --ip-subtext: #526273; --ip-input-bg: #fff; --ip-input-border: #cbd5e1; --ip-input-text: #0f172a;
	--ip-ok: #137344; --ip-ok-soft: rgba(22,163,74,.12); --ip-shadow: 0 2px 10px rgba(15,23,42,.06);
	--ip-modal-bg: #fff; --ip-code-bg: #f8fafc; --ip-code-text: #0f172a; --ip-hero-bg: #fbfdff; --ip-halo: 0,108,225;
}
#app[skin="ROG"] { background-color: #0b070e; }
#app[skin="TUF"] { background-color: #0e0e10; }
#app[skin="TS"], #app[skin="TX"] { background-color: #060c10; }
#app[skin="ROG"] #FormTitle > tbody > tr > td, #app[skin="ROG"] #FormTitle > tr > td { background: var(--ip-panel-bg) !important; border: 1px solid rgba(255,255,255,.08); }
#app[skin="TUF"] #FormTitle > tbody > tr > td, #app[skin="TUF"] #FormTitle > tr > td { background: var(--ip-panel-bg) !important; border: 1px solid rgba(255,158,27,.22); }
#app[skin="TS"] #FormTitle > tbody > tr > td, #app[skin="TS"] #FormTitle > tr > td, #app[skin="TX"] #FormTitle > tbody > tr > td, #app[skin="TX"] #FormTitle > tr > td { background: var(--ip-panel-bg) !important; border: 1px solid rgba(46,217,195,.24); }

/* ==================== Base / Header / Cards ==================== */
.ip-wrap, .ip-wrap * { box-sizing: border-box; }
.ip-wrap { padding: 14px 16px 18px; color: var(--ip-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; font-size: 13px; line-height: 1.5; text-align: left; }
.ip-wrap a { color: var(--ip-link); text-decoration: none; }
.ip-wrap a:hover { text-decoration: underline; }
.ip-wrap a.ip-btn:hover { text-decoration: none; }
.ip-wrap code { color: var(--ip-accent); font: 12px Consolas,monospace; }
.ip-hidden { display: none !important; }
.ip-header { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding-bottom: 12px; }
.ip-title-group { display: flex; flex-direction: column; align-items: flex-start; gap: 7px; }
.ip-title { font-size: 19px; font-weight: 700; letter-spacing: .2px; line-height: 1.2; color: var(--ip-text); }
.ip-meta-row { display: flex; align-items: center; flex-wrap: wrap; gap: 0; }
.ip-badge { display: inline-flex; align-items: center; padding: 2px 8px; border-radius: var(--ip-radius-pill); font-size: 11px; font-weight: 600; border: 1px solid var(--ip-accent-border); background: var(--ip-accent-soft) !important; color: var(--ip-accent) !important; white-space: nowrap; }
.ip-meta-row .ip-badge { background: transparent !important; color: var(--ip-subtext) !important; border: none; border-radius: 0; padding: 0; font-size: 11.5px; font-weight: 500; line-height: 14px; }
.ip-meta-row .ip-badge + .ip-badge { margin-left: 9px; padding-left: 9px; border-left: 1px solid var(--ip-border); }
.ip-badge-neutral { border-color: var(--ip-border); background: var(--ip-surface-alt) !important; color: var(--ip-muted) !important; }
.ip-meta-row .ip-badge-link { color: var(--ip-link) !important; }
.ip-card { background: var(--ip-surface); border: 1px solid var(--ip-border); border-radius: var(--ip-radius); padding: 14px 16px; margin-bottom: 12px; box-shadow: var(--ip-shadow); }
#app[skin="ROG"] .ip-card { border-color: rgba(255,53,53,.20); }
#app[skin="TUF"] .ip-card { border-color: rgba(255,158,27,.24); }
#app[skin="TS"] .ip-card-hero, #app[skin="TX"] .ip-card-hero { border-color: rgba(46,217,195,.42); box-shadow: inset 0 2px 0 0 #2ed9c3,var(--ip-shadow); }
.ip-card-head { display: flex; align-items: center; border-bottom: 1px solid var(--ip-border); margin: -4px 0 11px; }
.ip-card-title { display: inline-flex; align-items: center; gap: 7px; padding: 6px 5px 11px; margin: 0 0 -1px; border-bottom: 2px solid var(--ip-accent); color: var(--ip-text); font-size: 14px; font-weight: 700; line-height: 20px; }
.ip-card-title .ip-icon { width: 16px; height: 16px; color: var(--ip-link); }
.ip-card-hero { position: relative; isolation: isolate; padding: 17px 18px 14px; }
.ip-card-hero:before { content: ""; position: absolute; inset: 1px; z-index: -1; border-radius: inherit; pointer-events: none; background: radial-gradient(ellipse at 29% -14%,rgba(var(--ip-halo),.14),transparent 65%),linear-gradient(115deg,rgba(var(--ip-halo),.035),transparent 70%),var(--ip-hero-bg); }
.ip-icon { width: 14px; height: 14px; flex: none; vertical-align: middle; pointer-events: none; }
.ip-status-top { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
.ip-status-pill { display: inline-flex; align-items: center; gap: 6px; line-height: 1.4; padding: 3px 9px; border-radius: 999px; background: var(--ip-surface-alt); border: 1px solid var(--ip-border); font-size: 12px; font-weight: 600; color: var(--ip-muted); white-space: nowrap; }
.ip-status-pill.is-running { background: var(--ip-ok-soft); border-color: rgba(34,197,94,.24); color: var(--ip-ok); }
.ip-status-pill.is-warn { background: var(--ip-warn-soft); border-color: rgba(245,158,11,.28); color: var(--ip-warn); }
.ip-status-pill.is-error { background: var(--ip-err-soft); border-color: rgba(239,68,68,.28); color: var(--ip-err); }
.ip-status-pill.is-pending { color: var(--ip-link); }
.ip-dot { width: 7px; height: 7px; border-radius: 50%; background: #64748b !important; flex-shrink: 0; }
.ip-dot.running { background: var(--ip-ok) !important; } .ip-dot.warn { background: var(--ip-warn) !important; } .ip-dot.error { background: var(--ip-err) !important; } .ip-dot.pending { background: var(--ip-link) !important; }
.ip-quick-actions { display: flex; align-items: center; gap: 9px; flex-wrap: wrap; }

/* Multicast source - proxy - clients animation */
.ip-proxy-anim { display: none; position: absolute; z-index: -1; top: 1px; left: 45%; width: 33%; height: 91px; pointer-events: none; color: var(--ip-accent); opacity: .85; }
.ip-proxy-halo { opacity: .10; transform-origin: 125px 48px; }
.ip-proxy-ring { transform-origin: 125px 48px; }
.ip-proxy-path { stroke-dasharray: 3 5; }
.ip-proxy-packet { opacity: 0; }
.ip-source-wave { opacity: .45; }
@media (min-width: 760px) { .ip-card-hero.is-running .ip-proxy-anim { display: block; } }
@media (min-width: 760px) and (prefers-reduced-motion: no-preference) {
	.ip-proxy-halo { animation: ip-proxy-halo 3.4s ease-in-out infinite; }
	.ip-proxy-ring { animation: ip-proxy-spin 16s linear infinite; }
	.ip-proxy-path { animation: ip-proxy-flow 3s linear infinite; }
	.ip-source-wave { animation: ip-source-wave 2.8s ease-in-out infinite; }
	.ip-source-wave.w2 { animation-delay: -.9s; }
	.ip-proxy-packet.in { animation: ip-proxy-in 4.8s ease-in-out infinite; }
	.ip-proxy-packet.out1 { animation: ip-proxy-out1 4.8s ease-in-out infinite; animation-delay: -1.6s; }
	.ip-proxy-packet.out2 { animation: ip-proxy-out2 4.8s ease-in-out infinite; animation-delay: -3.2s; }
}
@keyframes ip-proxy-halo { 0%,100% { opacity:.07; transform:scale(.88); } 50% { opacity:.22; transform:scale(1.14); } }
@keyframes ip-proxy-spin { to { transform:rotate(360deg); } }
@keyframes ip-proxy-flow { to { stroke-dashoffset:-32; } }
@keyframes ip-source-wave { 0%,100% { opacity:.3; } 50% { opacity:1; } }
@keyframes ip-proxy-in { 0% { opacity:0; transform:translate(62px,48px); } 15% { opacity:1; } 85% { opacity:1; } 100% { opacity:0; transform:translate(96px,48px); } }
@keyframes ip-proxy-out1 { 0% { opacity:0; transform:translate(154px,48px); } 15% { opacity:1; } 55% { opacity:1; transform:translate(174px,48px); } 85% { opacity:1; transform:translate(174px,35px); } 100% { opacity:0; transform:translate(187px,35px); } }
@keyframes ip-proxy-out2 { 0% { opacity:0; transform:translate(154px,48px); } 15% { opacity:1; } 55% { opacity:1; transform:translate(174px,48px); } 85% { opacity:1; transform:translate(174px,61px); } 100% { opacity:0; transform:translate(187px,61px); } }

/* ==================== Buttons / Switches ==================== */
.ip-btn { display: inline-flex; align-items: center; justify-content: center; gap: 5px; padding: 6px 12px; border-radius: var(--ip-radius-sm); border: 1px solid var(--ip-border); background: rgba(255,255,255,.07); color: var(--ip-text) !important; font-family: inherit; font-size: 12px; font-weight: 500; cursor: pointer; text-decoration: none; transition: all .18s ease; line-height: 1.3; white-space: nowrap; height: auto; }
#app.ip-ui-light .ip-btn { background: rgba(15,23,42,.05); }
.ip-btn:hover { border-color: var(--ip-accent-border); background: var(--ip-accent-soft); color: var(--ip-link) !important; text-decoration: none; }
.ip-btn-primary { border: 1px solid var(--ip-btn-border); background: var(--ip-btn-bg); color: var(--ip-btn-text) !important; font-weight: 600; padding: 6px 14px; font-size: 12.5px; }
.ip-btn-primary:hover { border-color: var(--ip-accent); background: var(--ip-btn-hover); color: var(--ip-btn-text) !important; }
.ip-btn-back { height: 32px; padding: 3px 8px; gap: 7px; background: transparent; color: var(--ip-muted) !important; }
.ip-back-icon { width: 16px; height: 16px; color: var(--ip-link); flex-shrink: 0; transition: transform .18s ease; }
.ip-btn-back:hover .ip-back-icon { transform: translateX(-2px); }
.ip-btn-sm { padding: 4px 10px; font-size: 12px; min-height: 29px; }
.ip-quick-actions .ip-btn-tool { gap: 8px; min-height: 36px; padding: 7px 15px; font-size: 13px; font-weight: 600; line-height: 18px; border-color: rgba(var(--ip-halo),.56); background: rgba(var(--ip-halo),.10); }
.ip-btn-tool .ip-icon { width: 17px; height: 17px; color: var(--ip-link); }
.ip-btn-quiet { border-color: transparent; background: transparent; min-height: 30px; padding: 4px 6px; color: var(--ip-muted) !important; }
.ip-btn-quiet:hover { background: var(--ip-accent-soft); border-color: var(--ip-border); color: var(--ip-text) !important; }
.ip-master-switch { display: inline-flex; align-items: center; gap: 10px; padding: 5px 0 5px 8px; cursor: pointer; user-select: none; }
.ip-master-switch-label { font-size: 13px; font-weight: 600; color: var(--ip-text); }
.ip-switch { position: relative; display: inline-block; width: 42px; height: 22px; flex-shrink: 0; }
.ip-switch input { opacity: 0; width: 0; height: 0; position: absolute; }
.ip-slider { position: absolute; cursor: pointer; inset: 0; background: rgba(148,163,184,.38) !important; border: 1px solid rgba(148,163,184,.45); border-radius: 999px; transition: .2s ease; }
.ip-slider:before { position: absolute; content: ""; height: 16px; width: 16px; left: 2px; bottom: 2px; background: #fff; border-radius: 50%; transition: .2s ease; box-shadow: 0 1px 3px rgba(0,0,0,.35); }
.ip-switch input:checked + .ip-slider { background: var(--ip-switch-on) !important; border-color: var(--ip-accent); }
.ip-switch input:checked + .ip-slider:before { transform: translateX(20px); }
.ip-switch-sm { width: 36px; height: 20px; }
.ip-switch-sm .ip-slider:before { width: 14px; height: 14px; }
.ip-switch-sm input:checked + .ip-slider:before { transform: translateX(16px); }
.ip-wrap button:focus-visible, .ip-wrap a:focus-visible, .ip-switch input:focus-visible + .ip-slider { outline: 2px solid var(--ip-link); outline-offset: 3px; }

/* ==================== Status / Settings ==================== */
.ip-metrics { width: 100%; margin-top: 12px; border-collapse: collapse; }
.ip-metrics th, .ip-metrics td { padding: 6px 10px 6px 0; border: 0; background: transparent; font-size: 12px; text-align: left; }
.ip-metrics th { width: 15%; color: var(--ip-subtext); font-weight: 500; white-space: nowrap; }
.ip-metrics td { width: 35%; color: var(--ip-text); word-break: break-word; }
.ip-metrics a { color: var(--ip-subtext) !important; }
.ip-metrics a:hover { color: var(--ip-link) !important; }
.ip-inline-warn { margin-top: 10px; padding: 9px 11px; border: 1px solid rgba(240,173,78,.4); border-radius: var(--ip-radius-sm); background: var(--ip-warn-soft); color: var(--ip-warn); font-size: 12px; line-height: 1.6; }
.ip-inline-warn .ip-btn { margin-top: 8px; }
.ip-settings-table { width: 100%; border: 0; border-collapse: collapse; display: block; }
.ip-settings-table tbody { display: block; }
.ip-settings-table tr { display: flex; align-items: center; justify-content: space-between; gap: 16px; min-height: 54px; padding: 7px 0; border-bottom: 1px solid var(--ip-border); }
.ip-settings-table tr:last-child { border-bottom: 0; }
.ip-settings-table th { flex: 1; width: auto; padding: 0; border: 0; background: transparent; color: var(--ip-text); font-size: 14px; font-weight: 600; text-align: left; }
.ip-settings-table th a { color: var(--ip-text); }
.ip-settings-table td { display: flex; align-items: center; justify-content: flex-end; gap: 8px; flex-shrink: 0; max-width: 68%; padding: 0; border: 0; background: transparent; }
.ip-input, .ip-settings-table select { min-height: 32px; padding: 5px 9px; border: 1px solid var(--ip-input-border) !important; border-radius: var(--ip-radius-sm); background: var(--ip-input-bg) !important; color: var(--ip-input-text) !important; font-family: Consolas,"Microsoft YaHei",monospace; font-size: 12px; outline: none; }
.ip-settings-table select { min-width: 210px; color-scheme: dark; }
#app.ip-ui-light .ip-settings-table select { color-scheme: light; }
.ip-input::placeholder { color: var(--ip-subtext); opacity: .7; }
#iptvproxy_upstream_custom, #iptvproxy_downstream_custom { width: 100px; }
#iptvproxy_altnet { width: 310px; }
#iptvproxy_udpxy_port, #iptvproxy_udpxy_clients { width: 100px; text-align: right; -moz-appearance: textfield; appearance: textfield; }
#iptvproxy_udpxy_port::-webkit-inner-spin-button, #iptvproxy_udpxy_port::-webkit-outer-spin-button,
#iptvproxy_udpxy_clients::-webkit-inner-spin-button, #iptvproxy_udpxy_clients::-webkit-outer-spin-button { -webkit-appearance: none; appearance: none; margin: 0; }
.ip-unit, .ip-playback { color: var(--ip-muted); font-size: 12px; }
.ip-playback { word-break: break-all; line-height: 1.7; }
.ip-note { padding: 10px 14px; border-radius: var(--ip-radius-sm); background: var(--ip-accent-soft); border: 1px solid var(--ip-accent-border); color: var(--ip-muted); font-size: 12px; line-height: 1.7; }

/* ==================== Log Modal ==================== */
.ip-modal-mask { position: fixed; inset: 0; z-index: 9999; background: rgba(5,10,14,.72); display: flex; align-items: center; justify-content: center; padding: 16px; }
.ip-modal, .ip-modal * { box-sizing: border-box; }
.ip-modal { width: 720px; max-width: 96vw; max-height: 88vh; display: flex; flex-direction: column; background: var(--ip-modal-bg); border: 1px solid var(--ip-accent-border); border-radius: var(--ip-radius); box-shadow: 0 18px 48px rgba(0,0,0,.55); color: var(--ip-text); font-family: -apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif; overflow: hidden; }
#app[skin="ROG"] .ip-modal { border-image: linear-gradient(88.88deg,#0a5edb 20%,#db0a2c 86%) 1; }
#app[skin="TUF"] .ip-modal { border-color: #ff9e1b; }
#app[skin="TS"] .ip-modal, #app[skin="TX"] .ip-modal { border-color: #2ed9c3; }
.ip-modal-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 12px 16px; border-bottom: 1px solid var(--ip-border); background: var(--ip-surface-alt); }
.ip-modal-title { font-size: 14px; font-weight: 700; display: flex; align-items: center; gap: 8px; }
.ip-modal-close { width: 28px; height: 28px; border-radius: 6px; border: 1px solid var(--ip-border); background: transparent; color: var(--ip-muted); font-size: 16px; line-height: 1; cursor: pointer; }
.ip-modal-close:hover { color: var(--ip-text); border-color: var(--ip-accent-border); }
.ip-modal-body { padding: 14px 16px; display: flex; flex-direction: column; gap: 8px; flex: 1; min-height: 0; }
.ip-modal-note { font-size: 12px; color: var(--ip-muted); }
.ip-modal-textarea { width: 100%; height: 360px; max-height: 58vh; padding: 10px 12px; border-radius: var(--ip-radius-sm); border: 1px solid var(--ip-input-border); background: var(--ip-code-bg); color: var(--ip-code-text); font-family: "JetBrains Mono",Consolas,"Lucida Console",monospace; font-size: 11.5px; line-height: 1.5; resize: none; outline: none; white-space: pre-wrap; word-break: break-word; overflow: auto; }
.ip-modal-foot { display: flex; align-items: center; justify-content: flex-end; gap: 8px; padding: 10px 16px; border-top: 1px solid var(--ip-border); background: var(--ip-surface-alt); flex-wrap: wrap; }
.FormTitle em { color: var(--ip-accent); font-style: normal; }
@media (max-width: 780px) {
	.ip-card { padding: 12px; } .ip-header { flex-direction: column; align-items: flex-start; }
	.ip-settings-table td { max-width: 70%; flex-wrap: wrap; }
	#iptvproxy_altnet { width: 100%; } .ip-settings-table select { min-width: 160px; }
}
</style>
<script type="text/javascript">
var dbus = {};
var count_down = -1, refresh_flag = 0;
var params_check = ["iptvproxy_quickleave","iptvproxy_firewall","iptvproxy_rpfilter","iptvproxy_watchdog","iptvproxy_force"];
var params_input = ["iptvproxy_mode","iptvproxy_upstream","iptvproxy_downstream","iptvproxy_altnet","iptvproxy_udpxy_port","iptvproxy_udpxy_clients"];
var params_default = {"iptvproxy_quickleave":"1","iptvproxy_firewall":"1","iptvproxy_rpfilter":"1","iptvproxy_watchdog":"1","iptvproxy_force":"0"};
var IFACE_CUSTOM = "__custom__";
helpcontent[99] = new Array("",
	"IPTV 信号从哪个口进来。不会选就留空，插件会自动挑一个能用的；拿不准先保持自动，机顶盒开机后可以点「诊断日志」看实际用的是哪个口。",
	"电视信号从哪个口转给家里的设备，一般就是局域网（br0），保持「自动探测」即可。",
	"只转发放行这些地址来的节目流。留空 = 不限制，一般不用填。",
	"换台更快：换台时立刻停掉上一路节目。个别老机顶盒如果出现闪断，就把它关掉。",
	"自动放行 IPTV 需要的流量，防火墙重启后也会自己补回来。建议保持勾选，否则内网设备可能收不到电视信号。",
	"有些节目流会被防火墙当成异常流量丢掉，勾上可以少丢包。电视能正常看就不用管；万一「有信号但黑屏」可以试着勾上。",
	"让程序一直运行：意外退出（比如宽带重拨）后会自动重新启动。建议保持开启。",
	"如果本机已经有一个同样的代理程序在跑，默认不去抢；勾上会先结束旧的，由本插件接管。",
	"状态栏「进程守护」的意思：正常 = 程序在运行，挂了会自动重启；未启用 = 没开「实时进程守护」；待启动 = 已开启但程序还没跑起来；异常 = 守护没生效，可以点「诊断日志」看原因。",
	"二选一运行：IGMP Proxy 把组播转发到内网，适合电视盒子直接播放组播；UDP Proxy 使用固件自带的 udpxy，把组播转成 HTTP 单播，适合手机/电脑等播放器。两种模式不会同时启动。",
	"udpxy 的 HTTP 监听端口，范围 1024-65535，默认 4022。",
	"同时通过 UDP Proxy 观看的最大客户端数，范围 1-5000，默认 10。家里设备多或多人同时看时再调大。"
);
String.prototype.myReplace=function(f,e){var reg=new RegExp(f,"g");return this.replace(reg,e);};
function init(){show_menu(menu_hook);build_hint_links();register_event();get_dbus_data();check_status();setTimeout(applyThemeContrast,60);}
function menu_hook(title,tab){tabtitle[tabtitle.length-1]=new Array("","IPTV Proxy");tablink[tablink.length-1]=new Array("","Module_iptvproxy.asp");}
function build_hint_links(){
	var hint_map=[["iptvproxy_upstream",1],["iptvproxy_downstream",2],["iptvproxy_altnet",3],["iptvproxy_quickleave",4],["iptvproxy_firewall",5],["iptvproxy_rpfilter",6],["iptvproxy_watchdog",7],["iptvproxy_force",8],["th_daemon",9],["iptvproxy_mode",10],["iptvproxy_udpxy_port",11],["iptvproxy_udpxy_clients",12]];
	for(var i=0;i<hint_map.length;i++){var el=E(hint_map[i][0]);if(!el)continue;var th=null;if(el.tagName=="TH")th=el;else{var node=el.parentNode;while(node&&!th){if(node.tagName=="TR"&&node.getElementsByTagName){var ths=node.getElementsByTagName("th");if(ths.length>0)th=ths[0];}node=node.parentNode;}}if(th)th.innerHTML='<a class="hintstyle" href="javascript:void(0);" onClick="openHint(99,'+hint_map[i][1]+');">'+th.innerHTML+'</a>';}
}
function parseRgb(str){if(!str)return null;var m=str.match(/rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*([\d.]+))?\s*\)/i);if(!m)return null;var a=typeof m[4]==="undefined"?1:parseFloat(m[4]);if(a===0)return null;return[parseInt(m[1],10),parseInt(m[2],10),parseInt(m[3],10)];}
function applyThemeContrast(){try{var app=document.getElementById("app");if(!app)return;if(window.parent&&window.parent.webWrapper){app.classList.add("ip-ui-light");return;}var target=document.querySelector("#FormTitle td")||document.body;var rgb=parseRgb(window.getComputedStyle(target).backgroundColor)||parseRgb(window.getComputedStyle(document.body).backgroundColor);if(rgb){var lum=.299*rgb[0]+.587*rgb[1]+.114*rgb[2];if(lum>155)app.classList.add("ip-ui-light");else app.classList.remove("ip-ui-light");}}catch(e){}}
function updateStatusVisual(state){var pill=E("ip_status_pill"),dot=E("ip_status_dot");pill.classList.remove("is-running","is-warn","is-error","is-pending");dot.classList.remove("running","warn","error","pending");if(state.indexOf("运行中")!=-1){pill.classList.add("is-running");dot.classList.add("running");E("ip_hero").classList.add("is-running");}else if(state.indexOf("未启用")!=-1){pill.classList.add("is-warn");dot.classList.add("warn");E("ip_hero").classList.remove("is-running");}else if(state.indexOf("未运行")!=-1||state.indexOf("异常")!=-1||state=="查询失败"){pill.classList.add("is-error");dot.classList.add("error");E("ip_hero").classList.remove("is-running");}else{pill.classList.add("is-pending");dot.classList.add("pending");E("ip_hero").classList.remove("is-running");}}
function get_dbus_data(){$.ajax({type:"GET",url:"/_api/iptvproxy_",dataType:"json",async:false,success:function(data){dbus=data.result[0]||{};conf2obj();show_hide_element();show_router_state();fill_iface_selects();}});}
function conf2obj(){for(var i=0;i<params_check.length;i++){var k=params_check[i];if(E(k)){var v=dbus[k];if(typeof v=="undefined"||v==null||v=="")v=params_default[k];E(k).checked=v!="0";}}for(var j=0;j<params_input.length;j++){var key=params_input[j];if(E(key)&&dbus[key])$("#"+key).val(dbus[key]);}if(dbus["iptvproxy_version"]&&E("iptvproxy_version"))E("iptvproxy_version").innerHTML="&nbsp;v"+dbus["iptvproxy_version"];}
function show_hide_element(){var enabled=dbus["iptvproxy_enable"]=="1";E("iptvproxy_master_enable").checked=enabled;E("iptvproxy_apply_2").style.display=enabled?"":"none";if(E("iptvproxy_enable"))E("iptvproxy_enable").value=enabled?"1":"0";toggle_mode_fields();}
function toggle_mode_fields(){var mode=E("iptvproxy_mode")?E("iptvproxy_mode").value:"igmp",isUdp=mode=="udp",udpIds=["ig_udpxy_port_row","ig_udpxy_clients_row","ig_udpxy_playback_row"],igmpIds=["ig_altnet_row","ig_quickleave_row","ig_force_row"];for(var i=0;i<udpIds.length;i++)if(E(udpIds[i]))E(udpIds[i]).style.display=isUdp?"":"none";for(var j=0;j<igmpIds.length;j++)if(E(igmpIds[j]))E(igmpIds[j]).style.display=isUdp?"none":"";show_router_state();}
function fill_iface_selects(){var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvproxy_config.sh","params":["ifaces"],"fields":""};$.ajax({type:"POST",url:"/_api/",async:true,data:JSON.stringify(postData),dataType:"json",success:function(response){var g=String(response.result).split("|"),autoUp="自动探测",pu=g[2]==null?"":String(g[2]).replace(/^\s+|\s+$/g,"");if(pu!="")autoUp="自动探测（优先 "+pu+"）";build_iface_select("iptvproxy_upstream",g[0],autoUp);build_iface_select("iptvproxy_downstream",g[1],"自动探测（LAN 接口）");},error:function(){build_iface_select("iptvproxy_upstream","","自动探测");build_iface_select("iptvproxy_downstream","","自动探测（LAN 接口）");}});}
function build_iface_select(sid,list,autoText){var sel=E(sid);if(!sel)return;var saved=dbus&&dbus[sid]?dbus[sid]:"",opts=['<option value="">'+autoText+'</option>'],seen={},arr=String(list||"").replace(/^\s+|\s+$/g,"").split(/\s+/);for(var i=0;i<arr.length;i++){var v=arr[i];if(v==""||seen[v])continue;seen[v]=1;opts.push('<option value="'+v+'">'+v+'</option>');}opts.push('<option value="'+IFACE_CUSTOM+'">其它接口（手动填写）</option>');sel.innerHTML=opts.join("");var inp=E(sid+"_custom");if(inp)inp.value="";if(saved=="")sel.value="";else if(seen[saved])sel.value=saved;else{sel.value=IFACE_CUSTOM;if(inp)inp.value=saved;}toggle_iface_custom(sid);}
function toggle_iface_custom(sid){var sel=E(sid),inp=E(sid+"_custom");if(sel&&inp)inp.style.display=sel.value==IFACE_CUSTOM?"":"none";}
function iface_value(sid){var sel=E(sid);if(!sel)return"";if(sel.value==IFACE_CUSTOM){var inp=E(sid+"_custom");return inp?String(inp.value).replace(/^\s+|\s+$/g,""):"";}return sel.value;}
function show_router_state(){var mr='<% nvram_get("mr_enable_x"); %>',mode=E("iptvproxy_mode")?E("iptvproxy_mode").value:"igmp";if(mode=="udp"){E("iptvproxy_router_state").innerHTML="就绪（UDP 模式不占用 IGMP）";E("ig_mr_warn").style.display="none";}else if(mr==""||mr=="0"){E("iptvproxy_router_state").innerHTML="就绪";E("ig_mr_warn").style.display="none";}else{E("iptvproxy_router_state").innerHTML="未就绪：固件自身的「启动组播路由」已开启";E("ig_mr_warn").style.display="";}}
function register_event(){$("#iptvproxy_upstream").change(function(){toggle_iface_custom("iptvproxy_upstream");});$("#iptvproxy_downstream").change(function(){toggle_iface_custom("iptvproxy_downstream");});$("#iptvproxy_mode").change(function(){toggle_mode_fields();});$(document).on("change","#iptvproxy_master_enable",function(){save(this.checked?1:0);});$("#LoadingBar").on("click",function(e){if(e.target===this)count_down=-1;});}
function check_status2(id){
	$.ajax({type:"POST",async:true,cache:false,url:"/_result/"+id,dataType:"json",success:function(response){
		if(typeof response.result == "number"){setTimeout("check_status2("+response.result+");",1000);}else{
			var parts=String(response.result).split("|"),state=parts[0]||"未知";E("iptvproxy_status").innerHTML=state;updateStatusVisual(state);
			E("iptvproxy_ifaces").innerHTML=parts.length>1&&parts[1]!=""?parts[1]:"未生成配置";E("iptvproxy_daemon").innerHTML=parts.length>2&&parts[2]!=""?parts[2]:"未知";E("iptvproxy_mode_status").innerHTML=parts.length>3&&parts[3]!=""?parts[3]:"未知";
			var play=parts.length>4?parts[4]:"";E("iptvproxy_play_url").innerHTML=play!=""?play:"仅 UDP Proxy 模式使用";E("ig_play_row").style.display=play!=""?"":"none";setTimeout("check_status();",10000);}
	}});
}
function check_status(){
	var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvproxy_config.sh","params":["status"],"fields":""};
	$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){
		if(typeof response.result == "number"){check_status2(response.result);}else{
			var parts=String(response.result).split("|"),state=parts[0]||"未知";E("iptvproxy_status").innerHTML=state;updateStatusVisual(state);
			E("iptvproxy_ifaces").innerHTML=parts.length>1&&parts[1]!=""?parts[1]:"未生成配置";E("iptvproxy_daemon").innerHTML=parts.length>2&&parts[2]!=""?parts[2]:"未知";E("iptvproxy_mode_status").innerHTML=parts.length>3&&parts[3]!=""?parts[3]:"未知";
			var play=parts.length>4?parts[4]:"";E("iptvproxy_play_url").innerHTML=play!=""?play:"仅 UDP Proxy 模式使用";E("ig_play_row").style.display=play!=""?"":"none";setTimeout("check_status();",10000);}
	},error:function(){E("iptvproxy_status").innerHTML="查询失败";updateStatusVisual("查询失败");E("iptvproxy_ifaces").innerHTML="查询失败";E("iptvproxy_daemon").innerHTML="查询失败";E("iptvproxy_mode_status").innerHTML="查询失败";E("iptvproxy_play_url").innerHTML="查询失败";setTimeout("check_status();",10000);}});
}
function save(flag){
	var db_iptvproxy={};db_iptvproxy["iptvproxy_enable"]=flag?String(flag):"0";
	for(var i=0;i<params_check.length;i++)db_iptvproxy[params_check[i]]=E(params_check[i]).checked?"1":"0";
	for(var j=0;j<params_input.length;j++)if(E(params_input[j]))db_iptvproxy[params_input[j]]=E(params_input[j]).value;
	db_iptvproxy["iptvproxy_upstream"]=iface_value("iptvproxy_upstream");db_iptvproxy["iptvproxy_downstream"]=iface_value("iptvproxy_downstream");
	if(E("iptvproxy_mode")&&E("iptvproxy_mode").value=="udp"){var p=parseInt(String(E("iptvproxy_udpxy_port").value||"4022"),10),c=parseInt(String(E("iptvproxy_udpxy_clients").value||"10"),10);if(isNaN(p)||p<1024||p>65535){alert("UDP Proxy 端口必须是 1024-65535 之间的数字");return;}if(isNaN(c)||c<1||c>5000){alert("UDP Proxy 最大客户端数必须是 1-5000 之间的数字");return;}}
	var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvproxy_config.sh","params":["web_submit"],"fields":db_iptvproxy};$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(response){if(response.result==id)get_log(2);}});
}
function do_cmd(cmd){var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvproxy_config.sh","params":[cmd],"fields":""};$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(){get_log(0);},error:function(){get_log(0);}});}
function do_log(){var id=parseInt(Math.random()*100000000),postData={"id":id,"method":"iptvproxy_config.sh","params":["log"],"fields":""};$.ajax({type:"POST",url:"/_api/",data:JSON.stringify(postData),dataType:"json",success:function(){get_log(1);},error:function(){get_log(1);}});}
function get_log(flag){showALLoadingBar();$.ajax({url:"/_temp/iptvproxy_log.txt",type:"GET",cache:false,dataType:"text",success:function(response){var area=E("log_content"),text=""+response;if(text.search("IG01P05X")!=-1){area.value=text.myReplace("IG01P05X"," ");area.scrollTop=area.scrollHeight;if(flag==1){count_down=-1;refresh_flag=0;}else{count_down=6;refresh_flag=1;}count_down_close();return false;}area.value=text.myReplace("IG01P05X"," ");area.scrollTop=area.scrollHeight;setTimeout(function(){get_log(flag);},500);},error:function(){E("loading_block_title").innerHTML="暂无日志信息 ...";E("log_content").value="日志文件为空，请关闭本窗口！";refresh_flag=0;count_down=-1;count_down_close();return false;}});}
function showALLoadingBar(){document.scrollingElement.scrollTop=0;E("loading_block_title").innerHTML="IPTV Proxy 日志信息";E("LoadingBar").classList.remove("ip-hidden");}
function hideALLoadingBar(){E("LoadingBar").classList.add("ip-hidden");if(refresh_flag=="1"){if(typeof refreshpage=="function")refreshpage();else location.reload();}}
function copyTextarea(id){var el=E(id);if(!el)return;if(navigator.clipboard&&navigator.clipboard.writeText)navigator.clipboard.writeText(el.value);else{el.select();document.execCommand("copy");}}
function count_down_close(){if(count_down=="0"){hideALLoadingBar();return;}if(count_down<0){E("ok_button1").innerHTML="关闭";return false;}E("ok_button1").innerHTML="自动关闭（"+count_down+"）";--count_down;setTimeout(function(){count_down_close();},1000);}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
	<div id="TopBanner"></div><div id="Loading" class="popup_bg"></div>
	<div id="LoadingBar" class="ip-modal-mask ip-hidden"><div class="ip-modal" role="dialog" aria-modal="true" aria-labelledby="loading_block_title"><div class="ip-modal-head"><div class="ip-modal-title"><span id="loading_block_title">IPTV Proxy 日志信息</span><span class="ip-badge ip-badge-neutral">查看中</span></div><button type="button" class="ip-modal-close" onclick="hideALLoadingBar();" title="关闭">&times;</button></div><div class="ip-modal-body"><div class="ip-modal-note">请等待日志显示完毕，在此期间请不要刷新本页面。</div><textarea id="log_content" class="ip-modal-textarea" readonly="readonly" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea></div><div class="ip-modal-foot"><button type="button" class="ip-btn ip-btn-sm" onclick="do_log();">刷新日志</button><button type="button" class="ip-btn ip-btn-sm" onclick="copyTextarea('log_content');">复制日志</button><button type="button" id="ok_button1" class="ip-btn ip-btn-primary ip-btn-sm" onclick="hideALLoadingBar();">关闭</button></div></div></div>
	<table class="content" align="center" cellpadding="0" cellspacing="0"><tr><td width="17">&nbsp;</td><td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td><td valign="top"><div id="tabMenu" class="submenuBlock"></div><table width="98%" border="0" align="left" cellpadding="0" cellspacing="0"><tr><td align="left" valign="top"><table width="760px" border="0" cellpadding="0" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle"><tr><td bgcolor="#4D595D" colspan="3" valign="top">
		<div class="ip-wrap">
			<div class="ip-header"><div class="ip-title-group"><span class="ip-title">IPTV Proxy</span><div class="ip-meta-row"><span class="ip-badge">插件版本<span id="iptvproxy_version"></span></span><a class="ip-badge ip-badge-link" href="https://github.com/2TimesMeta/koolcenter_iptvproxy/blob/main/Changelog.txt" target="_blank" rel="noopener noreferrer">更新日志 ↗</a></div><div class="ip-meta-row"><span class="ip-badge ip-badge-neutral">IGMP 组播转发 / UDP HTTP 单播</span></div></div><button type="button" id="return_btn" class="ip-btn ip-btn-back" onclick="reload_Soft_Center();"><svg class="ip-back-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 14 4 9 9 4"></polyline><path d="M20 20v-7a4 4 0 0 0-4-4H4"></path></svg><span>返回软件中心</span></button></div>
			<div id="ip_hero" class="ip-card ip-card-hero">
				<svg class="ip-proxy-anim" viewBox="0 0 250 96" fill="none" aria-hidden="true" focusable="false">
					<circle class="ip-proxy-halo" cx="125" cy="48" r="32" fill="currentColor"/>
					<g stroke="currentColor" stroke-width="1.1" stroke-linecap="round" stroke-linejoin="round">
						<rect x="15" y="31" width="44" height="34" rx="5" fill="var(--ip-hero-bg)" fill-opacity=".88"/><path d="M24 55V41l7-5 7 5v14M43 42h7M43 48h7M43 54h7"/>
						<path class="ip-source-wave" d="M17 26c4-4 8-4 12 0"/><path class="ip-source-wave w2" d="M13 21c7-7 14-7 21 0"/>
						<path class="ip-proxy-path" d="M59 48h38M153 48h21M174 48V35h13M174 48v13h13" stroke-opacity=".45"/>
						<circle class="ip-proxy-ring" cx="125" cy="48" r="28" stroke-dasharray="3 5" stroke-opacity=".55"/>
						<circle cx="125" cy="48" r="17" fill="var(--ip-hero-bg)" fill-opacity=".92"/><path d="M116 45a10 10 0 0 1 16-5l3 3M134 51a10 10 0 0 1-16 5l-3-3M135 36v7h-7M115 60v-7h7"/>
						<rect x="188" y="24" width="44" height="23" rx="4" fill="var(--ip-hero-bg)" fill-opacity=".88"/><rect x="188" y="50" width="44" height="23" rx="4" fill="var(--ip-hero-bg)" fill-opacity=".88"/><path d="M201 43h18M210 43v4M201 69h18M210 69v4"/>
					</g>
					<g class="ip-proxy-packet in" fill="currentColor"><circle r="5" opacity=".16"/><circle r="2.2"/></g><g class="ip-proxy-packet out1" fill="var(--ip-ok)"><circle r="5" opacity=".16"/><circle r="2.2"/></g><g class="ip-proxy-packet out2" fill="var(--ip-ok)"><circle r="5" opacity=".16"/><circle r="2.2"/></g>
					<g fill="currentColor" font-family="inherit" text-anchor="middle"><text x="37" y="81" font-size="8" font-weight="600">IPTV</text><text x="125" y="84" font-size="8" opacity=".6">IGMP / UDP</text><text x="210" y="39" font-size="7">Client 1</text><text x="210" y="65" font-size="7">Client 2</text></g>
				</svg>
				<div class="ip-status-top"><span id="ip_status_pill" class="ip-status-pill is-pending" role="status" aria-live="polite"><span id="ip_status_dot" class="ip-dot pending"></span><span id="iptvproxy_status">查询中...</span></span><label class="ip-master-switch" for="iptvproxy_master_enable"><span class="ip-master-switch-label">启用 IPTV Proxy</span><span class="ip-switch"><input id="iptvproxy_master_enable" type="checkbox" aria-label="启用 IPTV Proxy 插件总开关"/><span class="ip-slider"></span></span></label></div>
				<table class="ip-metrics"><tbody><tr><th>组播流向</th><td colspan="3" id="iptvproxy_ifaces">查询中...</td></tr><tr><th id="th_daemon">进程守护</th><td id="iptvproxy_daemon">查询中...</td><th>代理模式</th><td id="iptvproxy_mode_status">查询中...</td></tr><tr id="ig_play_row" style="display:none;"><th>UDP 播放地址</th><td colspan="3" id="iptvproxy_play_url"></td></tr><tr><th>固件环境</th><td colspan="3" id="iptvproxy_router_state"></td></tr></tbody></table>
				<div id="ig_mr_warn" class="ip-inline-warn" style="display:none;">路由器自身的「启动组播路由」已开启，会和本插件争用 IGMP，必须先关闭。<br/><button type="button" class="ip-btn ip-btn-sm" onclick="do_cmd('mr_off');">一键关闭路由器自身组播路由</button></div>
				<div class="ip-status-top" style="margin-top:10px;padding-top:10px;border-top:1px solid var(--ip-border);"><div class="ip-quick-actions"><button type="button" class="ip-btn ip-btn-sm" onclick="do_log();"><span>诊断日志</span></button><a class="ip-btn ip-btn-sm ip-btn-quiet" href="https://github.com/2TimesMeta/koolcenter_iptvproxy" target="_blank" rel="noopener noreferrer">项目地址 ↗</a></div><div class="ip-quick-actions"><button type="button" id="iptvproxy_apply_2" class="ip-btn ip-btn-sm ip-btn-tool ip-btn-primary" style="display:none;" onclick="save(2);"><svg class="ip-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6v5h-5M4 18v-5h5M6.1 9a7 7 0 0 1 11.5-2.6L20 9M4 15l2.4 2.6A7 7 0 0 0 17.9 15"/></svg><span>重启</span></button></div></div>
			</div>
			<div id="iptvproxy_settings" class="ip-card"><div class="ip-card-head"><div class="ip-card-title"><svg class="ip-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 6h3m5 0h10M3 18h10m5 0h3M3 12h8m5 0h5"/><circle cx="8.5" cy="6" r="2.5"/><circle cx="13.5" cy="12" r="2.5"/><circle cx="15.5" cy="18" r="2.5"/></svg><span>代理设置</span></div></div>
				<table class="ip-settings-table"><tbody>
					<tr><th>代理模式</th><td><select id="iptvproxy_mode"><option value="igmp" selected>IGMP Proxy（组播转发）</option><option value="udp">UDP Proxy（HTTP 单播）</option></select></td></tr>
					<tr><th>上游接口</th><td><select id="iptvproxy_upstream"></select><input type="text" id="iptvproxy_upstream_custom" class="ip-input" style="display:none" placeholder="例：vlan3"/></td></tr>
					<tr><th>下游接口</th><td><select id="iptvproxy_downstream"></select><input type="text" id="iptvproxy_downstream_custom" class="ip-input" style="display:none" placeholder="例：br1"/></td></tr>
					<tr id="ig_altnet_row"><th>组播源网段</th><td><input type="text" id="iptvproxy_altnet" class="ip-input" placeholder="例：10.0.0.0/8 192.168.0.0/16"/></td></tr>
					<tr id="ig_quickleave_row"><th>快速换台</th><td><label class="ip-switch ip-switch-sm" for="iptvproxy_quickleave"><input id="iptvproxy_quickleave" type="checkbox"/><span class="ip-slider"></span></label></td></tr>
					<tr><th>添加防火墙组播规则</th><td><label class="ip-switch ip-switch-sm" for="iptvproxy_firewall"><input id="iptvproxy_firewall" type="checkbox"/><span class="ip-slider"></span></label></td></tr>
					<tr><th>关闭反向路径过滤</th><td><label class="ip-switch ip-switch-sm" for="iptvproxy_rpfilter"><input id="iptvproxy_rpfilter" type="checkbox"/><span class="ip-slider"></span></label></td></tr>
					<tr><th>实时进程守护</th><td><label class="ip-switch ip-switch-sm" for="iptvproxy_watchdog"><input id="iptvproxy_watchdog" type="checkbox"/><span class="ip-slider"></span></label></td></tr>
					<tr id="ig_force_row"><th>强制接管</th><td><label class="ip-switch ip-switch-sm" for="iptvproxy_force"><input id="iptvproxy_force" type="checkbox"/><span class="ip-slider"></span></label></td></tr>
					<tr id="ig_udpxy_port_row"><th>UDP Proxy 端口</th><td><input type="number" id="iptvproxy_udpxy_port" class="ip-input" min="1024" max="65535" placeholder="默认 4022"/><span class="ip-unit">1024–65535</span></td></tr>
					<tr id="ig_udpxy_clients_row"><th>UDP Proxy 最大客户端数</th><td><input type="number" id="iptvproxy_udpxy_clients" class="ip-input" min="1" max="5000" placeholder="默认 10"/><span class="ip-unit">1–5000</span></td></tr>
					<tr id="ig_udpxy_playback_row"><th>UDP 播放地址格式</th><td><span class="ip-playback">http://路由器IP:端口/udp/组播地址:端口/</span></td></tr>
				</tbody></table>
			</div>
			<input type="hidden" id="iptvproxy_enable" value="" />
			<div class="ip-note">点击设置项标签可查看说明。IGMP 与 UDP 模式二选一运行；切换模式后，仅显示当前模式需要的配置项。</div>
		</div>
	</td></tr></table></td></tr></table></td></tr></table>
	<div id="footer"></div>
</body>
</html>
