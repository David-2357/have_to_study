/// Modular CSS and JavaScript assets for the official YouTube IFrame Player API
/// integration in LocalCast. Served at `/youtube.css` and `/youtube.js`.
String buildLocalCastYoutubeCss() => r'''
/* Responsive LocalCast + YouTube 2-column layout (preserves Pomodoro side panel) */
.shell.yt-open {
  max-width: 1220px;
}

.cast-workspace {
  display: block;
}

.shell.yt-open .cast-workspace {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 400px;
  gap: 20px;
  align-items: start;
}

.cast-timer-pane {
  width: 100%;
  min-width: 0;
}

.cast-youtube-pane {
  width: 100%;
  min-width: 0;
}

/* Keep offscreen with valid YouTube minimum viewport when pane is collapsed while audio plays */
.cast-youtube-pane.is-collapsed-audio {
  position: fixed;
  width: 240px;
  height: 135px;
  opacity: 0.001;
  pointer-events: none;
  overflow: hidden;
  left: -9999px;
  top: 0;
}

/* Consistent SVG stroke system */
.yt-svg {
  width: 16px;
  height: 16px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.85;
  stroke-linecap: round;
  stroke-linejoin: round;
  flex-shrink: 0;
}
.yt-svg.sm {
  width: 14px;
  height: 14px;
}

/* Topbar YouTube toggle */
.yt-toggle-btn {
  height: 36px;
  padding: 0 11px;
  border-radius: 10px;
  border: 1px solid var(--border);
  background: var(--surface);
  color: var(--text-sec);
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  font-size: 12.5px;
  font-weight: 700;
  transition: background 0.15s, color 0.15s, border-color 0.15s;
}
.yt-toggle-btn:hover {
  background: var(--surface-var);
  color: var(--text);
}
.yt-toggle-btn.active {
  background: var(--text);
  color: var(--surface);
  border-color: var(--text);
}
.yt-toggle-btn:focus-visible,
.yt-view-btn:focus-visible,
.yt-load-btn:focus-visible,
.yt-icon-ctrl:focus-visible,
.yt-play-btn:focus-visible,
.yt-ghost-btn:focus-visible,
.yt-rate-select:focus-visible {
  outline: 2px solid var(--primary);
  outline-offset: 2px;
}

/* Main YouTube surface */
.yt-surface {
  padding: 16px;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

/* Top toolbar: URL field + Video/Audio segmented switch */
.yt-toolbar {
  display: flex;
  align-items: center;
  gap: 10px;
}

.yt-url-form {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
  min-width: 0;
}

.yt-input-wrap {
  position: relative;
  flex: 1;
  min-width: 0;
  display: flex;
  align-items: center;
}

.yt-input-icon {
  position: absolute;
  left: 11px;
  width: 14px;
  height: 14px;
  fill: none;
  stroke: var(--text-muted);
  stroke-width: 1.85;
  stroke-linecap: round;
  stroke-linejoin: round;
  pointer-events: none;
}

.yt-url-input {
  width: 100%;
  height: 38px;
  border-radius: 10px;
  border: 1px solid var(--border);
  background: var(--surface-var);
  color: var(--text);
  padding: 0 34px 0 32px;
  font-size: 13px;
  font-weight: 500;
  outline: none;
  transition: border-color 0.15s, background 0.15s;
}
.yt-url-input::placeholder {
  color: var(--text-muted);
}
.yt-url-input:focus {
  border-color: var(--primary);
  background: var(--surface);
}

.yt-input-clear {
  position: absolute;
  right: 6px;
  width: 26px;
  height: 26px;
  border: none;
  border-radius: 7px;
  background: transparent;
  color: var(--text-muted);
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}
.yt-input-clear:hover {
  background: var(--border);
  color: var(--text);
}

.yt-load-btn {
  height: 38px;
  padding: 0 14px;
  border: none;
  border-radius: 10px;
  background: var(--text);
  color: var(--surface);
  font-size: 12.5px;
  font-weight: 700;
  cursor: pointer;
  flex-shrink: 0;
  transition: opacity 0.15s;
}
.yt-load-btn:hover {
  opacity: 0.88;
}
.yt-load-btn:disabled {
  opacity: 0.45;
  cursor: not-allowed;
}

.yt-view-seg {
  display: inline-flex;
  background: var(--surface-var);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 3px;
  gap: 2px;
  flex-shrink: 0;
}
.yt-view-btn {
  height: 30px;
  border: none;
  background: transparent;
  color: var(--text-sec);
  font-size: 12px;
  font-weight: 700;
  padding: 0 9px;
  border-radius: 7px;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  gap: 5px;
  transition: background 0.15s, color 0.15s;
}
.yt-view-btn.active {
  background: var(--surface);
  color: var(--text);
  box-shadow: 0 1px 3px rgba(15, 23, 42, 0.08);
}

/* Inline feedback banners */
.yt-banner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 9px 12px;
  border-radius: 10px;
  font-size: 12.5px;
  font-weight: 600;
  line-height: 1.35;
}
.yt-banner.error {
  background: rgba(220, 38, 38, 0.1);
  color: var(--danger);
  border: 1px solid rgba(220, 38, 38, 0.24);
}
.yt-banner.info {
  background: var(--surface-var);
  color: var(--text);
  border: 1px solid var(--border);
}
.yt-banner-close {
  width: 26px;
  height: 26px;
  border: none;
  border-radius: 7px;
  background: transparent;
  color: var(--text-sec);
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: background 0.14s, color 0.14s;
}
.yt-banner-close:hover {
  background: var(--border);
  color: var(--text);
}
.yt-banner.autoplay {
  background: var(--primary-bg);
  color: var(--primary);
  border: 1px solid rgba(183, 65, 52, 0.30);
}
.yt-banner-btn {
  border: none;
  border-radius: 8px;
  background: var(--primary-solid);
  color: #FFFFFF;
  font-size: 12px;
  font-weight: 700;
  padding: 6px 11px;
  cursor: pointer;
  flex-shrink: 0;
}

/* Stage: 16:9 cinema canvas, never destroys iframe on audio-only switch */
.yt-stage-shell {
  position: relative;
  width: 100%;
  border-radius: 14px;
  overflow: hidden;
  background: var(--surface-var);
}

.yt-video-wrap {
  position: relative;
  width: 100%;
  aspect-ratio: 16 / 9;
  background: #090D16;
}
.yt-player-mount,
.yt-video-wrap iframe {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  border: 0;
}

/* Valid 240x135 offscreen viewport keeps YouTube audio active without destroying iframe */
.yt-video-wrap.is-audio-only {
  position: fixed;
  width: 240px;
  height: 135px;
  opacity: 0.001;
  pointer-events: none;
  overflow: hidden;
  aspect-ratio: auto;
  left: -9999px;
  top: 0;
}

.yt-empty-stage {
  aspect-ratio: 16 / 9;
  min-height: 200px;
  max-height: 360px;
  padding: 24px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  gap: 8px;
  border: 1px dashed var(--border);
  border-radius: 14px;
}
.yt-empty-svg {
  width: 30px;
  height: 30px;
  fill: none;
  stroke: var(--text-muted);
  stroke-width: 1.5;
  stroke-linecap: round;
  stroke-linejoin: round;
  margin-bottom: 2px;
}
.yt-empty-title {
  font-size: 14px;
  font-weight: 700;
  color: var(--text);
}
.yt-empty-desc {
  font-size: 12.5px;
  color: var(--text-sec);
  max-width: 360px;
  line-height: 1.45;
}

/* Audio-only strip */
.yt-audio-card {
  padding: 14px 16px;
  display: flex;
  align-items: center;
  gap: 14px;
  border: 1px solid var(--border);
  border-radius: 14px;
  background: var(--surface-var);
}
.yt-audio-art {
  width: 52px;
  height: 52px;
  border-radius: 10px;
  background: var(--surface);
  border: 1px solid var(--border);
  color: var(--text-sec);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  overflow: hidden;
}
.yt-audio-art img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.yt-audio-meta {
  flex: 1;
  min-width: 0;
}
.yt-audio-title {
  font-size: 13.5px;
  font-weight: 700;
  color: var(--text);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.yt-audio-sub {
  font-size: 12px;
  color: var(--text-sec);
  margin-top: 2px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.yt-audio-actions {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}
.yt-audio-pl-badge {
  display: inline-flex;
  align-items: center;
  height: 32px;
  padding: 0 11px;
  border-radius: 9px;
  background: var(--surface);
  color: var(--text-sec);
  border: 1px solid var(--border);
  font-size: 13px;
  font-weight: 800;
  letter-spacing: -0.01em;
  font-variant-numeric: tabular-nums;
  white-space: nowrap;
}
.yt-ghost-btn {
  height: 32px;
  padding: 0 11px;
  border-radius: 8px;
  border: 1px solid var(--border);
  background: var(--surface);
  color: var(--text);
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  flex-shrink: 0;
}
.yt-ghost-btn:hover {
  background: var(--border);
}

/* Integrated Playback Controls Deck */
.yt-controls-box {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.yt-meta-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  min-width: 0;
}

.yt-seek-row {
  display: flex;
  align-items: center;
  gap: 10px;
}
.yt-time-lbl {
  font-size: 11px;
  font-weight: 600;
  color: var(--text-sec);
  font-variant-numeric: tabular-nums;
  min-width: 36px;
}
.yt-time-lbl.right {
  text-align: right;
}
.yt-slider {
  flex: 1;
  accent-color: var(--primary);
  cursor: pointer;
  height: 4px;
}

.yt-deck-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}

.yt-track-title {
  font-size: 13.5px;
  font-weight: 700;
  color: var(--text);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  min-width: 0;
  flex: 1;
}
.yt-playlist-badge {
  font-size: 11px;
  font-weight: 700;
  color: var(--text-sec);
  font-variant-numeric: tabular-nums;
  padding: 3px 8px;
  border-radius: 7px;
  background: var(--surface-var);
  flex-shrink: 0;
}

.yt-transport-group {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.yt-icon-ctrl {
  width: 34px;
  height: 34px;
  border-radius: 9px;
  border: none;
  background: transparent;
  color: var(--text-sec);
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  transition: background 0.14s, color 0.14s;
}
.yt-icon-ctrl:hover:not(:disabled) {
  background: var(--surface-var);
  color: var(--text);
}
.yt-icon-ctrl:disabled {
  opacity: 0.35;
  cursor: not-allowed;
}
.yt-icon-ctrl.active {
  color: var(--primary);
  background: var(--primary-bg);
}

.yt-play-btn {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  border: none;
  background: var(--primary-solid);
  color: #FFFFFF;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  margin: 0 2px;
  transition: opacity 0.14s, transform 0.08s;
}
.yt-play-btn:hover:not(:disabled) {
  opacity: 0.92;
}
.yt-play-btn:active:not(:disabled) {
  transform: scale(0.96);
}
.yt-play-btn:disabled {
  opacity: 0.45;
  cursor: not-allowed;
}

.yt-volume-group {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
.yt-vol-slider {
  width: 72px;
  accent-color: var(--primary);
  cursor: pointer;
  height: 4px;
}
.yt-rate-select {
  height: 30px;
  border-radius: 8px;
  border: 1px solid var(--border);
  background: var(--surface-var);
  color: var(--text);
  font-size: 11.5px;
  font-weight: 700;
  padding: 0 6px;
  cursor: pointer;
  font-variant-numeric: tabular-nums;
}

/* Quiet Sync Footer */
.yt-footer-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding-top: 10px;
  border-top: 1px solid var(--border);
  flex-wrap: wrap;
}

.yt-sync-status {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-size: 12px;
  font-weight: 600;
  color: var(--text-sec);
}
.yt-sync-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: var(--text-muted);
  flex-shrink: 0;
}
.yt-sync-status.synced .yt-sync-dot {
  background: var(--teal);
}
.yt-sync-status.synced {
  color: var(--text);
}
.yt-sync-status.manual .yt-sync-dot {
  background: var(--primary);
}

.yt-break-toggle {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
}
.yt-break-label {
  font-size: 12px;
  font-weight: 600;
  color: var(--text-sec);
}
.yt-switch {
  position: relative;
  width: 40px;
  height: 22px;
  border-radius: 999px;
  border: 1px solid var(--border);
  background: var(--surface-var);
  cursor: pointer;
  padding: 0;
  flex-shrink: 0;
  transition: background 0.18s, border-color 0.18s;
}
.yt-switch.on {
  background: var(--primary-solid);
  border-color: var(--primary-solid);
}
.yt-switch-thumb {
  position: absolute;
  top: 2px;
  left: 2px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  background: #FFFFFF;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.22);
  transition: transform 0.18s;
}
.yt-switch.on .yt-switch-thumb {
  transform: translateX(18px);
}
.yt-switch:focus-visible {
  outline: 2px solid var(--primary);
  outline-offset: 2px;
}

/* Responsive Breakpoints */
@media (max-width: 979px) {
  .shell.yt-open {
    max-width: 680px;
  }
  .shell.yt-open .cast-workspace {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 640px) {
  .yt-toolbar {
    flex-wrap: wrap;
  }
  .yt-url-form {
    flex: 1 1 100%;
  }
  .yt-deck-row {
    grid-template-columns: 1fr;
    gap: 10px;
  }
  .yt-transport-group {
    justify-content: center;
  }
  .yt-volume-group {
    justify-content: space-between;
    width: 100%;
  }
  .yt-vol-slider {
    flex: 1;
    width: auto;
  }
}
''';

String buildLocalCastYoutubeJs() => r'''
(() => {
  const STORAGE_KEYS = {
    panelOpen: 'hts_yt_panel_open',
    viewMode: 'hts_yt_view_mode', // 'video' | 'audio'
    continueBreaks: 'hts_yt_continue_breaks',
    lastUrl: 'hts_yt_last_url',
    volume: 'hts_yt_volume'
  };

  const VIDEO_ID_RE = /^[A-Za-z0-9_-]{11}$/;
  const PLAYLIST_ID_RE = /^[A-Za-z0-9_-]{10,64}$/;
  const HMS_RE = /^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s)?$/;
  const ALLOWED_HOSTS = new Set([
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'music.youtube.com',
    'youtu.be',
    'www.youtu.be',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com'
  ]);

  const $ = (id) => document.getElementById(id);

  const state = {
    panelOpen: localStorage.getItem(STORAGE_KEYS.panelOpen) === 'true',
    viewMode: localStorage.getItem(STORAGE_KEYS.viewMode) === 'audio' ? 'audio' : 'video',
    continueDuringBreaks: localStorage.getItem(STORAGE_KEYS.continueBreaks) === 'true',
    volume: (() => {
      const v = Number(localStorage.getItem(STORAGE_KEYS.volume));
      return Number.isFinite(v) ? Math.max(0, Math.min(100, Math.round(v))) : 80;
    })(),
    source: null,
    apiStatus: 'idle', // 'idle' | 'loading' | 'ready' | 'failed'
    player: null,
    playerReady: false,
    playerState: -1,
    isMuted: false,
    isLoop: false,
    isShuffle: false,
    shuffleOrder: [],
    shufflePos: 0,
    unavailableIndices: new Set(),
    isSeeking: false,
    pausedByTimer: false,
    manuallyPausedByUser: false,
    consecutivePlaylistErrors: 0,
    autoSkippedCount: 0,
    autoSkipTimer: null,
    playlistTryIndex: 0,
    pendingInitialErrorCode: null,
    lastEffectiveTimerState: null,
    pendingProgrammaticAction: null, // 'play' | 'pause' | null
    pendingActionExpiresAt: 0,
    autoplayCheckTimer: null,
    progressTimer: null,
    apiTimeoutTimer: null,
    strings: {}
  };

  function str(key, fallback) {
    return (state.strings && state.strings[key]) || fallback;
  }

  function parseTimestampSeconds(raw) {
    if (!raw) return 0;
    const cleaned = String(raw).trim().toLowerCase();
    if (/^\d+$/.test(cleaned)) return Math.max(0, parseInt(cleaned, 10));
    const m = HMS_RE.exec(cleaned);
    if (!m) return 0;
    const h = parseInt(m[1] || '0', 10);
    const min = parseInt(m[2] || '0', 10);
    const s = parseInt(m[3] || '0', 10);
    return Math.max(0, h * 3600 + min * 60 + s);
  }

  function parseYouTubeUrl(rawInput) {
    const trimmed = String(rawInput || '').trim();
    if (!trimmed) return null;
    const candidate = /^https?:\/\//i.test(trimmed) ? trimmed : ('https://' + trimmed);
    let url;
    try {
      url = new URL(candidate);
    } catch (_) {
      return null;
    }
    if (url.protocol !== 'http:' && url.protocol !== 'https:') return null;
    const host = url.hostname.toLowerCase();
    if (!ALLOWED_HOSTS.has(host)) return null;

    const segments = url.pathname.split('/').filter(Boolean);
    const params = url.searchParams;
    let videoId = null;
    let playlistId = null;

    if (host === 'youtu.be' || host === 'www.youtu.be') {
      if (segments.length > 0) videoId = segments[0];
      playlistId = params.get('list');
    } else {
      const first = (segments[0] || '').toLowerCase();
      if (first === 'watch') {
        videoId = params.get('v');
        playlistId = params.get('list');
      } else if (first === 'playlist') {
        playlistId = params.get('list');
      } else if ((first === 'embed' || first === 'shorts' || first === 'live' || first === 'v') && segments.length >= 2) {
        if (segments[1].toLowerCase() === 'videoseries') {
          playlistId = params.get('list');
        } else {
          videoId = segments[1];
          playlistId = params.get('list');
        }
      } else {
        videoId = params.get('v');
        playlistId = params.get('list');
      }
    }

    const validVideo = videoId && VIDEO_ID_RE.test(videoId) ? videoId : null;
    const validPlaylist = playlistId && PLAYLIST_ID_RE.test(playlistId) ? playlistId : null;
    if (!validVideo && !validPlaylist) return null;

    const startSeconds = parseTimestampSeconds(params.get('t') || params.get('start'));
    const rawIdx = parseInt(params.get('index') || '0', 10);
    const playlistIndex = Number.isFinite(rawIdx) && rawIdx > 0 ? rawIdx - 1 : 0;

    let normalizedUrl;
    if (validVideo && validPlaylist) {
      normalizedUrl = 'https://www.youtube.com/watch?v=' + validVideo + '&list=' + validPlaylist;
    } else if (validVideo) {
      normalizedUrl = 'https://www.youtube.com/watch?v=' + validVideo;
    } else {
      normalizedUrl = 'https://www.youtube.com/playlist?list=' + validPlaylist;
    }

    return {
      videoId: validVideo,
      playlistId: validPlaylist,
      startSeconds,
      playlistIndex,
      normalizedUrl,
      isPlaylist: !!validPlaylist
    };
  }

  function formatTime(sec) {
    if (!Number.isFinite(sec) || sec < 0) return '0:00';
    const total = Math.floor(sec);
    const h = Math.floor(total / 3600);
    const m = Math.floor((total % 3600) / 60);
    const s = total % 60;
    const ss = String(s).padStart(2, '0');
    if (h > 0) return h + ':' + String(m).padStart(2, '0') + ':' + ss;
    return m + ':' + ss;
  }

  function setError(message) {
    const el = $('ytErrorBanner');
    if (!el) return;
    if (!message) {
      el.classList.add('hidden');
      el.textContent = '';
    } else {
      el.textContent = message;
      el.classList.remove('hidden');
    }
  }

  function setAutoplayBanner(visible) {
    const el = $('ytAutoplayBanner');
    if (!el) return;
    el.classList.toggle('hidden', !visible);
  }

  function renderSkipBanner() {
    const el = $('ytSkipBanner');
    const txt = $('ytSkipText');
    if (!el || !txt) return;
    if (state.autoSkippedCount <= 0) {
      el.classList.add('hidden');
      txt.textContent = '';
      return;
    }
    const tpl = state.autoSkippedCount === 1
      ? str('skippedOne', '1 unavailable video was skipped automatically.')
      : str('skippedMany', '{count} unavailable videos were skipped automatically.');
    txt.textContent = tpl.replace('{count}', String(state.autoSkippedCount));
    el.classList.remove('hidden');
  }

  function mapYouTubeErrorCode(code) {
    switch (Number(code)) {
      case 2:
        return str('errInvalidParam', 'Invalid YouTube video or playlist ID.');
      case 5:
        return str('errHtml5', 'This video cannot be played in this browser player.');
      case 100:
        return str('errNotFound', 'Video not found (removed or private).');
      case 101:
      case 150:
        return str('errEmbedRestricted', 'The video owner does not allow embedded playback.');
      case 153:
        return str('errConfig', 'YouTube player configuration error. Reload the page and try again.');
      default:
        return str('errGeneric', 'YouTube playback error (code ' + code + ').');
    }
  }

  function markProgrammatic(action) {
    state.pendingProgrammaticAction = action;
    state.pendingActionExpiresAt = performance.now() + 1800;
  }

  function consumeProgrammatic(expectedAction) {
    if (
      state.pendingProgrammaticAction === expectedAction &&
      performance.now() <= state.pendingActionExpiresAt
    ) {
      state.pendingProgrammaticAction = null;
      return true;
    }
    return false;
  }

  function safePlayerCall(fn, fallback = undefined) {
    try {
      return fn();
    } catch (_) {
      return fallback;
    }
  }

  function scheduleAutoplayCheck() {
    clearTimeout(state.autoplayCheckTimer);
    state.autoplayCheckTimer = setTimeout(() => {
      if (!state.player || !state.playerReady || !state.source) return;
      if (state.manuallyPausedByUser || state.pausedByTimer) return;
      const st = safePlayerCall(() => state.player.getPlayerState(), -1);
      if (st !== 1 && st !== 3) {
        setAutoplayBanner(true);
      }
    }, 2800);
  }

  function executeProgrammaticPlay() {
    if (!state.player || !state.playerReady || !state.source) return;
    setAutoplayBanner(false);
    markProgrammatic('play');
    safePlayerCall(() => state.player.playVideo());
    scheduleAutoplayCheck();
  }

  function executeProgrammaticPause() {
    if (!state.player || !state.playerReady || !state.source) return;
    clearTimeout(state.autoplayCheckTimer);
    setAutoplayBanner(false);
    markProgrammatic('pause');
    safePlayerCall(() => state.player.pauseVideo());
  }

  function classifyTimerState(snapshot) {
    if (!snapshot) return null;
    if (snapshot.mode === 'unbounded') {
      return snapshot.unbounded && snapshot.unbounded.isRunning ? 'focus_running' : 'focus_paused';
    }
    const p = snapshot.pomodoro || {};
    const isBreak = p.phase === 'shortBreak' || p.phase === 'longBreak';
    if (isBreak) {
      return p.status === 'running' ? 'break_running' : 'break_paused';
    }
    return p.status === 'running' ? 'focus_running' : 'focus_paused';
  }

  function isPlayerActive() {
    return state.playerState === 1 || state.playerState === 3;
  }

  function applyTimerTransition(effectiveState) {
    const prev = state.lastEffectiveTimerState;
    state.lastEffectiveTimerState = effectiveState;

    // Prevent duplicate commands on repeated 5s watchdog broadcasts or unchanged reconnects
    if (prev === effectiveState) return;
    if (!state.source || !state.playerReady) return;

    if (effectiveState === 'focus_running') {
      if (state.manuallyPausedByUser) {
        updateSyncBadge();
        return;
      }
      state.pausedByTimer = false;
      if (!isPlayerActive()) {
        executeProgrammaticPlay();
      }
      updateSyncBadge();
      return;
    }

    if (effectiveState === 'break_running') {
      if (state.continueDuringBreaks) {
        if (state.pausedByTimer && !state.manuallyPausedByUser && !isPlayerActive()) {
          state.pausedByTimer = false;
          executeProgrammaticPlay();
        }
        updateSyncBadge();
        return;
      }
      if (isPlayerActive()) {
        state.pausedByTimer = true;
        executeProgrammaticPause();
      }
      updateSyncBadge();
      return;
    }

    // focus_paused or break_paused
    if (isPlayerActive()) {
      state.pausedByTimer = true;
      executeProgrammaticPause();
    }
    updateSyncBadge();
  }

  function loadYouTubeApi() {
    if (window.YT && window.YT.Player) {
      state.apiStatus = 'ready';
      return Promise.resolve();
    }
    if (state.apiStatus === 'loading' && window.__htsYtApiPromise) {
      return window.__htsYtApiPromise;
    }

    state.apiStatus = 'loading';
    window.__htsYtApiPromise = new Promise((resolve, reject) => {
      clearTimeout(state.apiTimeoutTimer);
      state.apiTimeoutTimer = setTimeout(() => {
        if (state.apiStatus !== 'ready') {
          state.apiStatus = 'failed';
          reject(new Error('timeout'));
        }
      }, 12000);

      const prevCallback = window.onYouTubeIframeAPIReady;
      window.onYouTubeIframeAPIReady = () => {
        clearTimeout(state.apiTimeoutTimer);
        state.apiStatus = 'ready';
        if (typeof prevCallback === 'function') {
          try { prevCallback(); } catch (_) {}
        }
        resolve();
      };

      const existing = document.querySelector('script[src="https://www.youtube.com/iframe_api"]');
      if (!existing) {
        const tag = document.createElement('script');
        tag.src = 'https://www.youtube.com/iframe_api';
        tag.async = true;
        tag.onerror = () => {
          clearTimeout(state.apiTimeoutTimer);
          state.apiStatus = 'failed';
          reject(new Error('script_error'));
        };
        document.head.appendChild(tag);
      }
    });

    return window.__htsYtApiPromise;
  }

  function startProgressPoller() {
    clearInterval(state.progressTimer);
    state.progressTimer = setInterval(() => {
      if (!state.player || !state.playerReady || !state.source) return;
      refreshNowPlayingAndSeek();
    }, 500);
  }

  function stopProgressPoller() {
    clearInterval(state.progressTimer);
    state.progressTimer = null;
  }

  function createOrLoadPlayer(source, autoplayNow) {
    if (!state.source) return;
    // Cleanly tear down any previous player instance when switching to a brand-new URL
    // so video <-> playlist switches never retain stale YouTube playlist context.
    if (state.player) {
      stopProgressPoller();
      clearTimeout(state.autoplayCheckTimer);
      clearTimeout(state.autoSkipTimer);
      safePlayerCall(() => state.player.destroy());
      state.player = null;
      state.playerReady = false;
      state.playerState = -1;
    }
    state.consecutivePlaylistErrors = 0;
    state.autoSkippedCount = 0;
    state.playlistTryIndex = source.playlistIndex || 0;
    state.pendingInitialErrorCode = null;
    renderSkipBanner();

    const mount = $('ytPlayerMount');
    if (!mount) return;
    mount.innerHTML = '';
    const artEl = $('ytAudioArt');
    if (artEl) delete artEl.dataset.vid;
    const hostDiv = document.createElement('div');
    hostDiv.id = 'ytPlayerInternal';
    mount.appendChild(hostDiv);

    const playerVars = {
      autoplay: autoplayNow ? 1 : 0,
      rel: 0,
      modestbranding: 1,
      playsinline: 1,
      enablejsapi: 1,
      origin: window.location.origin
    };
    if (source.isPlaylist) {
      playerVars.listType = 'playlist';
      playerVars.list = source.playlistId;
      if (source.playlistIndex > 0) {
        playerVars.index = source.playlistIndex;
      }
    }
    if (source.startSeconds > 0) {
      playerVars.start = source.startSeconds;
    }

    const config = {
      host: 'https://www.youtube.com',
      width: '100%',
      height: '100%',
      playerVars,
      events: {
        onReady: (ev) => {
          state.playerReady = true;
          try {
            const iframe = ev.target.getIframe && ev.target.getIframe();
            if (iframe) {
              iframe.setAttribute('referrerpolicy', 'strict-origin-when-cross-origin');
            }
          } catch (_) {}
          safePlayerCall(() => ev.target.setVolume(state.volume));
          if (state.isMuted) safePlayerCall(() => ev.target.mute());
          if (source.isPlaylist) {
            state.isShuffle = false;
            resetPlaylistShuffleState();
            safePlayerCall(() => ev.target.setShuffle(false));
            safePlayerCall(() => ev.target.setLoop(state.isLoop));
          }

          if (autoplayNow) {
            markProgrammatic('play');
            safePlayerCall(() => ev.target.playVideo());
            scheduleAutoplayCheck();
          }

          if (state.pendingInitialErrorCode !== null) {
            const pendingCode = state.pendingInitialErrorCode;
            state.pendingInitialErrorCode = null;
            handlePlayerError(pendingCode);
          }

          populatePlaybackRates();
          refreshNowPlayingAndSeek();
          startProgressPoller();
          updateControlsState();
          updateSyncBadge();
        },
        onStateChange: (ev) => {
          handlePlayerStateChange(ev.data);
        },
        onError: (ev) => {
          handlePlayerError(ev.data);
        }
      }
    };

    if (source.videoId && !source.isPlaylist) {
      config.videoId = source.videoId;
    }

    state.player = new window.YT.Player('ytPlayerInternal', config);
  }

  function ensurePlayerAndLoad(source, autoplayNow) {
    setError('');
    setAutoplayBanner(false);
    state.source = source;
    state.pausedByTimer = !autoplayNow && state.lastEffectiveTimerState === 'break_running' && !state.continueDuringBreaks;
    state.manuallyPausedByUser = false;
    localStorage.setItem(STORAGE_KEYS.lastUrl, source.normalizedUrl);
    updateUiVisibility();
    updateSyncBadge();

    // Run synchronously inside click gesture when YT API is already preloaded
    if (window.YT && window.YT.Player) {
      state.apiStatus = 'ready';
      createOrLoadPlayer(source, autoplayNow);
      return;
    }

    loadYouTubeApi().then(() => {
      createOrLoadPlayer(source, autoplayNow);
    }).catch(() => {
      setError(str('errApiLoad', 'Could not load the YouTube IFrame Player API. Check your internet connection.'));
    });
  }

  function loadSourceIntoExistingPlayer(source, shouldPlay) {
    if (!state.player || !state.playerReady) return;
    if (shouldPlay) markProgrammatic('play');
    if (source.isPlaylist) {
      const payload = {
        list: source.playlistId,
        listType: 'playlist',
        index: source.playlistIndex || 0,
        startSeconds: source.startSeconds || 0
      };
      if (shouldPlay) {
        safePlayerCall(() => state.player.loadPlaylist(payload));
        scheduleAutoplayCheck();
      } else {
        safePlayerCall(() => state.player.cuePlaylist(payload));
      }
      state.isShuffle = false;
      resetPlaylistShuffleState();
      safePlayerCall(() => state.player.setShuffle(false));
      safePlayerCall(() => state.player.setLoop(state.isLoop));
    } else if (source.videoId) {
      const payload = {
        videoId: source.videoId,
        startSeconds: source.startSeconds || 0
      };
      if (shouldPlay) {
        safePlayerCall(() => state.player.loadVideoById(payload));
        scheduleAutoplayCheck();
      } else {
        safePlayerCall(() => state.player.cueVideoById(payload));
      }
    }
    refreshNowPlayingAndSeek();
    updateControlsState();
  }

  function buildShuffleOrder(length, anchorIndex) {
    const order = [];
    for (let i = 0; i < length; i++) {
      order.push(i);
    }
    for (let i = order.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const tmp = order[i];
      order[i] = order[j];
      order[j] = tmp;
    }
    if (typeof anchorIndex === 'number' && anchorIndex >= 0 && anchorIndex < length) {
      const pos = order.indexOf(anchorIndex);
      if (pos > 0) {
        const tmp = order[0];
        order[0] = order[pos];
        order[pos] = tmp;
      }
    }
    return order;
  }

  function ensureShuffleOrder(length, currentIdx) {
    if (!Array.isArray(state.shuffleOrder) || state.shuffleOrder.length !== length) {
      state.shuffleOrder = buildShuffleOrder(length, currentIdx);
      state.shufflePos = 0;
      return;
    }
    if (typeof currentIdx === 'number' && currentIdx >= 0 && currentIdx < length) {
      const pos = state.shuffleOrder.indexOf(currentIdx);
      if (pos >= 0) {
        state.shufflePos = pos;
      }
    }
  }

  function resetPlaylistShuffleState() {
    state.shuffleOrder = [];
    state.shufflePos = 0;
    state.unavailableIndices = new Set();
  }

  function advancePlaylist(direction, opts = {}) {
    if (!state.player || !state.playerReady) return false;
    const fromAutoEnd = !!opts.fromAutoEnd;
    const autoPlay = opts.autoPlay !== false;
    const livePlaylist = safePlayerCall(() => state.player.getPlaylist(), null);
    if (!Array.isArray(livePlaylist) || livePlaylist.length <= 1) {
      if (direction >= 0) {
        safePlayerCall(() => state.player.nextVideo());
      } else {
        safePlayerCall(() => state.player.previousVideo());
      }
      return true;
    }

    const len = livePlaylist.length;
    if (state.unavailableIndices.size >= len) {
      return false;
    }

    const rawIdx = safePlayerCall(() => state.player.getPlaylistIndex(), -1);
    const curIdx = rawIdx >= 0 && rawIdx < len
      ? rawIdx
      : ((state.playlistTryIndex % len) + len) % len;
    let targetIdx = -1;

    if (state.isShuffle) {
      ensureShuffleOrder(len, curIdx);
      let pos = state.shufflePos;
      for (let attempt = 0; attempt < len; attempt++) {
        pos += direction >= 0 ? 1 : -1;
        if (pos >= len) {
          if (fromAutoEnd && !state.isLoop) {
            return false;
          }
          // Fresh shuffle for the new cycle, avoiding immediate repeat of curIdx
          state.shuffleOrder = buildShuffleOrder(len, -1);
          if (len > 1 && state.shuffleOrder[0] === curIdx) {
            const swapIdx = 1 + Math.floor(Math.random() * (len - 1));
            const tmp = state.shuffleOrder[0];
            state.shuffleOrder[0] = state.shuffleOrder[swapIdx];
            state.shuffleOrder[swapIdx] = tmp;
          }
          pos = 0;
        } else if (pos < 0) {
          pos = len - 1;
        }
        const candidate = state.shuffleOrder[pos];
        if (!state.unavailableIndices.has(candidate)) {
          state.shufflePos = pos;
          targetIdx = candidate;
          break;
        }
      }
    } else {
      for (let step = 1; step <= len; step++) {
        if (fromAutoEnd && !state.isLoop && direction >= 0 && curIdx + step >= len) {
          return false;
        }
        const candidate = (curIdx + (direction >= 0 ? step : -step) + len) % len;
        if (!state.unavailableIndices.has(candidate)) {
          targetIdx = candidate;
          break;
        }
      }
    }

    if (targetIdx < 0) return false;
    state.playlistTryIndex = targetIdx;
    if (autoPlay) {
      markProgrammatic('play');
    }
    safePlayerCall(() => state.player.playVideoAt(targetIdx));
    if (autoPlay) {
      safePlayerCall(() => state.player.playVideo());
      scheduleAutoplayCheck();
    }
    return true;
  }

  function handlePlayerError(code) {
    const numCode = Number(code);
    if (!state.playerReady) {
      state.pendingInitialErrorCode = numCode;
      return;
    }

    const isSkippable =
      numCode === 5 || numCode === 100 || numCode === 101 || numCode === 150;
    const playlist = state.player
      ? safePlayerCall(() => state.player.getPlaylist(), null)
      : null;
    const hasLoadedPlaylist = Array.isArray(playlist) && playlist.length > 1;
    const isPl = hasLoadedPlaylist || !!(state.source && state.source.isPlaylist);
    const maxSkips = hasLoadedPlaylist ? playlist.length : 15;

    if (isSkippable && isPl) {
      if (hasLoadedPlaylist) {
        const curIdx = safePlayerCall(() => state.player.getPlaylistIndex(), -1);
        const failedIdx = curIdx >= 0 ? curIdx : state.playlistTryIndex;
        if (failedIdx >= 0 && failedIdx < playlist.length) {
          state.unavailableIndices.add(failedIdx);
        }
      }
      state.consecutivePlaylistErrors += 1;
      const hasRemainingPlayable =
        !hasLoadedPlaylist || state.unavailableIndices.size < playlist.length;
      if (state.consecutivePlaylistErrors < maxSkips && hasRemainingPlayable) {
        state.autoSkippedCount += 1;
        setError('');
        renderSkipBanner();
        clearTimeout(state.autoSkipTimer);
        state.autoSkipTimer = setTimeout(() => {
          if (!state.player || !state.playerReady || !state.source) return;
          const shouldPlay = !state.manuallyPausedByUser && !state.pausedByTimer;
          const livePlaylist = safePlayerCall(() => state.player.getPlaylist(), null);
          if (Array.isArray(livePlaylist) && livePlaylist.length > 1) {
            const advanced = advancePlaylist(1, { autoPlay: shouldPlay });
            if (!advanced) {
              setError(mapYouTubeErrorCode(code));
              updateControlsState();
            }
          } else if (state.source.playlistId) {
            state.playlistTryIndex += 1;
            const payload = {
              list: state.source.playlistId,
              listType: 'playlist',
              index: state.playlistTryIndex,
              startSeconds: 0
            };
            if (shouldPlay) {
              markProgrammatic('play');
              safePlayerCall(() => state.player.loadPlaylist(payload));
              scheduleAutoplayCheck();
            } else {
              safePlayerCall(() => state.player.cuePlaylist(payload));
            }
            safePlayerCall(() => state.player.setLoop(state.isLoop));
            safePlayerCall(() => state.player.setShuffle(false));
          } else {
            safePlayerCall(() => state.player.nextVideo());
          }
        }, 350);
        updateControlsState();
        return;
      }
    }

    setError(mapYouTubeErrorCode(code));
    updateControlsState();
  }

  function handlePlayerStateChange(ytState) {
    state.playerState = ytState;
    if (ytState === 1) { // PLAYING
      clearTimeout(state.autoplayCheckTimer);
      clearTimeout(state.autoSkipTimer);
      state.consecutivePlaylistErrors = 0;
      const curIdx = safePlayerCall(() => state.player.getPlaylistIndex(), -1);
      if (curIdx >= 0) {
        state.playlistTryIndex = curIdx;
        state.unavailableIndices.delete(curIdx);
        if (state.isShuffle) {
          const livePl = safePlayerCall(() => state.player.getPlaylist(), null);
          if (Array.isArray(livePl) && livePl.length > 1) {
            ensureShuffleOrder(livePl.length, curIdx);
          }
        }
      }
      setAutoplayBanner(false);
      setError('');
      if (!consumeProgrammatic('play')) {
        state.manuallyPausedByUser = false;
        state.pausedByTimer = false;
      }
      populatePlaybackRates();
    } else if (ytState === 2) { // PAUSED
      if (!consumeProgrammatic('pause')) {
        state.manuallyPausedByUser = true;
        state.pausedByTimer = false;
      }
    } else if (ytState === 0) { // ENDED
      state.pausedByTimer = false;
      if (state.source && state.source.isPlaylist && state.isShuffle && state.player && state.playerReady) {
        advancePlaylist(1, { fromAutoEnd: true, autoPlay: true });
      } else if (state.isLoop && state.source && !state.source.isPlaylist && state.player && state.playerReady) {
        markProgrammatic('play');
        safePlayerCall(() => state.player.seekTo(state.source.startSeconds || 0, true));
        safePlayerCall(() => state.player.playVideo());
      }
    }
    refreshNowPlayingAndSeek();
    updateControlsState();
    updateSyncBadge();
  }

  function populatePlaybackRates() {
    const sel = $('ytRateSelect');
    if (!sel || !state.player || !state.playerReady) return;
    const rates = safePlayerCall(() => state.player.getAvailablePlaybackRates(), null);
    if (!Array.isArray(rates) || rates.length === 0) return;
    const current = safePlayerCall(() => state.player.getPlaybackRate(), 1);
    sel.innerHTML = '';
    for (const r of rates) {
      const opt = document.createElement('option');
      opt.value = String(r);
      opt.textContent = r + '×';
      if (r === current) opt.selected = true;
      sel.appendChild(opt);
    }
  }

  function refreshNowPlayingAndSeek() {
    if (!state.player || !state.playerReady || !state.source) return;
    const data = safePlayerCall(() => state.player.getVideoData(), null) || {};
    const title = data.title || str('loadingTrack', 'YouTube');
    const author = data.author || '';
    const videoId = data.video_id || state.source.videoId || '';

    const titleEl = $('ytTrackTitle');
    if (titleEl) titleEl.textContent = title;

    const audioTitle = $('ytAudioTitle');
    if (audioTitle) audioTitle.textContent = title;
    const audioSub = $('ytAudioSub');
    if (audioSub) {
      audioSub.textContent = author || (state.playerState === 1
        ? str('playingAudio', 'Playing audio')
        : str('pausedAudio', 'Paused'));
    }

    const artEl = $('ytAudioArt');
    if (artEl && videoId && VIDEO_ID_RE.test(videoId)) {
      const thumbUrl = 'https://i.ytimg.com/vi/' + videoId + '/mqdefault.jpg';
      if (artEl.dataset.vid !== videoId) {
        artEl.dataset.vid = videoId;
        artEl.innerHTML = '';
        const img = document.createElement('img');
        img.src = thumbUrl;
        img.alt = '';
        img.onerror = () => { artEl.textContent = ''; };
        artEl.appendChild(img);
      }
    }

    const playlist = safePlayerCall(() => state.player.getPlaylist(), null);
    const plBadge = $('ytPlaylistBadge');
    const audioPlBadge = $('ytAudioPlaylistBadge');
    const isPl = Array.isArray(playlist) && playlist.length > 1;
    let plText = '';
    if (isPl) {
      const idx = safePlayerCall(() => state.player.getPlaylistIndex(), 0);
      plText = (idx + 1) + ' / ' + playlist.length;
    }
    if (plBadge) {
      if (isPl) {
        plBadge.textContent = plText;
        plBadge.classList.remove('hidden');
      } else {
        plBadge.classList.add('hidden');
      }
    }
    if (audioPlBadge) {
      if (isPl) {
        audioPlBadge.textContent = plText;
        audioPlBadge.classList.remove('hidden');
      } else {
        audioPlBadge.classList.add('hidden');
      }
    }

    const dur = safePlayerCall(() => state.player.getDuration(), 0) || 0;
    const cur = safePlayerCall(() => state.player.getCurrentTime(), 0) || 0;
    const curEl = $('ytCurTime');
    const durEl = $('ytDurTime');
    const seekEl = $('ytSeekSlider');
    if (curEl) curEl.textContent = formatTime(cur);
    if (durEl) durEl.textContent = formatTime(dur);
    if (seekEl && !state.isSeeking) {
      seekEl.max = String(dur > 0 ? Math.floor(dur) : 100);
      seekEl.value = String(dur > 0 ? Math.min(Math.floor(cur), Math.floor(dur)) : 0);
      seekEl.disabled = dur <= 0;
    }
  }

  function updateControlsState() {
    const ready = !!(state.player && state.playerReady && state.source);
    const isPlaying = state.playerState === 1;
    const playBtn = $('ytPlayPauseBtn');
    if (playBtn) {
      playBtn.disabled = !ready;
      playBtn.title = isPlaying ? str('pause', 'Pause') : str('play', 'Play');
    }
    $('ytIconPlay')?.classList.toggle('hidden', isPlaying);
    $('ytIconPause')?.classList.toggle('hidden', !isPlaying);

    const playlist = ready ? safePlayerCall(() => state.player.getPlaylist(), null) : null;
    const hasPl = Array.isArray(playlist) && playlist.length > 1;
    ['ytPrevBtn', 'ytNextBtn', 'ytShuffleBtn'].forEach((id) => {
      const btn = $(id);
      if (btn) {
        btn.classList.toggle('hidden', !hasPl);
        btn.disabled = !ready || !hasPl;
      }
    });
    const loopBtn = $('ytLoopBtn');
    if (loopBtn) {
      loopBtn.classList.toggle('hidden', !state.source);
      loopBtn.disabled = !ready;
      loopBtn.classList.toggle('active', state.isLoop);
    }
    $('ytShuffleBtn')?.classList.toggle('active', state.isShuffle);

    const isMutedEffective = state.isMuted || state.volume === 0;
    const muteBtn = $('ytMuteBtn');
    if (muteBtn) muteBtn.disabled = !ready;
    $('ytIconVol')?.classList.toggle('hidden', isMutedEffective);
    $('ytIconMuted')?.classList.toggle('hidden', !isMutedEffective);

    const volSlider = $('ytVolumeSlider');
    if (volSlider) {
      volSlider.disabled = !ready;
      volSlider.value = String(state.isMuted ? 0 : state.volume);
    }
    const rateSel = $('ytRateSelect');
    if (rateSel) rateSel.disabled = !ready;
  }

  function updateSyncBadge() {
    const pill = $('ytSyncPill');
    const textEl = $('ytSyncText');
    if (!pill || !textEl) return;
    pill.classList.remove('synced', 'manual');
    if (!state.source) {
      textEl.textContent = str('syncIdle', 'Timer sync ready');
      return;
    }
    if (state.manuallyPausedByUser) {
      pill.classList.add('manual');
      textEl.textContent = str('syncManualPause', 'Paused manually');
    } else if (state.pausedByTimer) {
      pill.classList.add('synced');
      textEl.textContent = str('syncAutoPaused', 'Paused by timer');
    } else {
      pill.classList.add('synced');
      textEl.textContent = str('syncActive', 'Synced with timer');
    }
  }

  function updateUiVisibility() {
    const shell = document.querySelector('.shell');
    const pane = $('ytPane');
    const toggleBtn = $('ytToggleBtn');
    const hasSrc = !!state.source;
    const isAudio = state.viewMode === 'audio';

    if (shell) shell.classList.toggle('yt-open', state.panelOpen);
    if (pane) {
      pane.classList.toggle('hidden', !state.panelOpen && !hasSrc);
      pane.classList.toggle('is-collapsed-audio', !state.panelOpen && hasSrc);
    }
    if (toggleBtn) {
      toggleBtn.classList.toggle('active', state.panelOpen);
      toggleBtn.setAttribute('aria-expanded', String(state.panelOpen));
    }

    $('ytEmptyStage')?.classList.toggle('hidden', hasSrc);
    const videoWrap = $('ytVideoWrap');
    if (videoWrap) {
      videoWrap.classList.toggle('hidden', !hasSrc);
      videoWrap.classList.toggle('is-audio-only', hasSrc && isAudio);
    }
    $('ytAudioCard')?.classList.toggle('hidden', !hasSrc || !isAudio);
    $('ytMetaBar')?.classList.toggle('hidden', !hasSrc || isAudio);
    $('ytControlsBox')?.classList.toggle('hidden', !hasSrc);
    $('ytClearBtn')?.classList.toggle('hidden', !hasSrc);

    $('ytModeVideoBtn')?.classList.toggle('active', !isAudio);
    $('ytModeAudioBtn')?.classList.toggle('active', isAudio);
  }

  function applyLocalizedStrings(stringsObj) {
    state.strings = stringsObj || {};
    const set = (id, key, fb) => {
      const el = $(id);
      if (el) el.textContent = str(key, fb);
    };
    set('ytToggleLabel', 'toggleLabel', 'YouTube');
    set('ytModeVideoLabel', 'modeVideo', 'Video');
    set('ytModeAudioLabel', 'modeAudio', 'Audio');
    set('ytLoadBtn', 'loadBtn', 'Load');
    set('ytEmptyTitle', 'emptyTitle', 'Paste a YouTube video or playlist URL');
    set('ytEmptyDesc', 'emptyDesc', 'Follows your Pomodoro timer and pauses on breaks unless enabled below.');
    set('ytAutoplayText', 'autoplayBlocked', 'Browser blocked autoplay. Click to enable playback.');
    set('ytAutoplayBtn', 'autoplayEnableBtn', 'Enable playback');
    set('ytShowVideoBtn', 'showVideo', 'Show video');
    set('ytContinueBreaksTitle', 'continueBreaksTitle', 'Continue during breaks');

    const input = $('ytUrlInput');
    if (input) input.placeholder = str('urlPlaceholder', 'Paste a YouTube video or playlist URL');
    updateSyncBadge();
    updateControlsState();
    renderSkipBanner();
  }

  function destroyPlayer() {
    stopProgressPoller();
    clearTimeout(state.autoplayCheckTimer);
    clearTimeout(state.autoSkipTimer);
    clearTimeout(state.apiTimeoutTimer);
    state.consecutivePlaylistErrors = 0;
    state.autoSkippedCount = 0;
    state.playlistTryIndex = 0;
    state.pendingInitialErrorCode = null;
    renderSkipBanner();
    if (state.player) {
      safePlayerCall(() => state.player.destroy());
      state.player = null;
    }
    state.playerReady = false;
    state.playerState = -1;
    state.source = null;
    state.pausedByTimer = false;
    state.manuallyPausedByUser = false;
    const mount = $('ytPlayerMount');
    if (mount) mount.innerHTML = '';
    setError('');
    setAutoplayBanner(false);
    updateUiVisibility();
    updateSyncBadge();
  }

  function bindEvents() {
    const toggleBtn = $('ytToggleBtn');
    if (toggleBtn) {
      toggleBtn.addEventListener('click', () => {
        state.panelOpen = !state.panelOpen;
        localStorage.setItem(STORAGE_KEYS.panelOpen, state.panelOpen ? 'true' : 'false');
        updateUiVisibility();
        if (state.panelOpen) {
          // Preload YouTube IFrame API so clicking Load preserves user gesture
          loadYouTubeApi().catch(() => {});
        }
      });
    }

    const urlForm = $('ytUrlForm');
    if (urlForm) {
      urlForm.addEventListener('submit', (e) => {
        e.preventDefault();
        const raw = ($('ytUrlInput')?.value || '').trim();
        const parsed = parseYouTubeUrl(raw);
        if (!parsed) {
          setError(str('errInvalidUrl', 'Please enter a valid YouTube video or playlist URL.'));
          return;
        }
        if ($('ytUrlInput')) $('ytUrlInput').value = parsed.normalizedUrl;
        const onPausedBreak =
          state.lastEffectiveTimerState === 'break_running' && !state.continueDuringBreaks;
        ensurePlayerAndLoad(parsed, !onPausedBreak);
      });
    }

    $('ytClearBtn')?.addEventListener('click', () => {
      localStorage.removeItem(STORAGE_KEYS.lastUrl);
      if ($('ytUrlInput')) $('ytUrlInput').value = '';
      destroyPlayer();
    });

    const setView = (mode) => {
      state.viewMode = mode;
      localStorage.setItem(STORAGE_KEYS.viewMode, mode);
      updateUiVisibility();
    };
    $('ytModeVideoBtn')?.addEventListener('click', () => setView('video'));
    $('ytModeAudioBtn')?.addEventListener('click', () => setView('audio'));
    $('ytShowVideoBtn')?.addEventListener('click', () => setView('video'));

    $('ytSkipCloseBtn')?.addEventListener('click', () => {
      state.autoSkippedCount = 0;
      renderSkipBanner();
    });

    $('ytAutoplayBtn')?.addEventListener('click', () => {
      setAutoplayBanner(false);
      state.manuallyPausedByUser = false;
      state.pausedByTimer = false;
      if (state.player && state.playerReady) {
        safePlayerCall(() => state.player.playVideo());
      }
    });

    $('ytPlayPauseBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      if (isPlayerActive()) {
        state.manuallyPausedByUser = true;
        state.pausedByTimer = false;
        markProgrammatic('pause');
        safePlayerCall(() => state.player.pauseVideo());
      } else {
        state.manuallyPausedByUser = false;
        state.pausedByTimer = false;
        setAutoplayBanner(false);
        markProgrammatic('play');
        safePlayerCall(() => state.player.playVideo());
      }
      updateSyncBadge();
    });

    $('ytPrevBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      clearTimeout(state.autoSkipTimer);
      state.consecutivePlaylistErrors = 0;
      advancePlaylist(-1, { autoPlay: !state.manuallyPausedByUser && !state.pausedByTimer });
    });
    $('ytNextBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      clearTimeout(state.autoSkipTimer);
      state.consecutivePlaylistErrors = 0;
      advancePlaylist(1, { autoPlay: !state.manuallyPausedByUser && !state.pausedByTimer });
    });
    $('ytLoopBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      state.isLoop = !state.isLoop;
      if (state.source && state.source.isPlaylist) {
        safePlayerCall(() => state.player.setLoop(state.isLoop));
      }
      updateControlsState();
    });
    $('ytShuffleBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      state.isShuffle = !state.isShuffle;
      safePlayerCall(() => state.player.setShuffle(false));
      if (state.isShuffle) {
        const livePl = safePlayerCall(() => state.player.getPlaylist(), null);
        if (Array.isArray(livePl) && livePl.length > 1) {
          const curIdx = safePlayerCall(() => state.player.getPlaylistIndex(), 0);
          state.shuffleOrder = buildShuffleOrder(livePl.length, curIdx);
          state.shufflePos = 0;
        }
      }
      updateControlsState();
    });

    const seekSlider = $('ytSeekSlider');
    if (seekSlider) {
      seekSlider.addEventListener('pointerdown', () => { state.isSeeking = true; });
      seekSlider.addEventListener('input', () => {
        if ($('ytCurTime')) $('ytCurTime').textContent = formatTime(Number(seekSlider.value));
      });
      const commitSeek = () => {
        state.isSeeking = false;
        if (state.player && state.playerReady) {
          safePlayerCall(() => state.player.seekTo(Number(seekSlider.value), true));
        }
      };
      seekSlider.addEventListener('change', commitSeek);
      seekSlider.addEventListener('pointerup', () => { state.isSeeking = false; });
    }

    $('ytMuteBtn')?.addEventListener('click', () => {
      if (!state.player || !state.playerReady) return;
      state.isMuted = !state.isMuted;
      if (state.isMuted) {
        safePlayerCall(() => state.player.mute());
      } else {
        safePlayerCall(() => state.player.unMute());
        safePlayerCall(() => state.player.setVolume(state.volume));
      }
      updateControlsState();
    });

    $('ytVolumeSlider')?.addEventListener('input', (e) => {
      const vol = Math.max(0, Math.min(100, parseInt(e.target.value, 10) || 0));
      state.volume = vol;
      localStorage.setItem(STORAGE_KEYS.volume, String(vol));
      if (state.player && state.playerReady) {
        if (vol === 0) {
          state.isMuted = true;
          safePlayerCall(() => state.player.mute());
        } else {
          state.isMuted = false;
          safePlayerCall(() => state.player.unMute());
          safePlayerCall(() => state.player.setVolume(vol));
        }
      }
      updateControlsState();
    });

    $('ytRateSelect')?.addEventListener('change', (e) => {
      const rate = parseFloat(e.target.value);
      if (state.player && state.playerReady && Number.isFinite(rate)) {
        safePlayerCall(() => state.player.setPlaybackRate(rate));
      }
    });

    const sw = $('ytContinueBreaksSwitch');
    if (sw) {
      const syncSwitchUi = () => {
        sw.classList.toggle('on', state.continueDuringBreaks);
        sw.setAttribute('aria-checked', String(state.continueDuringBreaks));
      };
      syncSwitchUi();
      sw.addEventListener('click', () => {
        state.continueDuringBreaks = !state.continueDuringBreaks;
        localStorage.setItem(STORAGE_KEYS.continueBreaks, state.continueDuringBreaks ? 'true' : 'false');
        syncSwitchUi();
        if (state.lastEffectiveTimerState === 'break_running' && state.source && state.playerReady) {
          if (state.continueDuringBreaks) {
            if (state.pausedByTimer && !state.manuallyPausedByUser && !isPlayerActive()) {
              state.pausedByTimer = false;
              executeProgrammaticPlay();
            }
          } else if (isPlayerActive()) {
            state.pausedByTimer = true;
            executeProgrammaticPause();
          }
          updateSyncBadge();
        }
      });
    }

    const savedUrl = localStorage.getItem(STORAGE_KEYS.lastUrl);
    if (savedUrl && $('ytUrlInput')) {
      $('ytUrlInput').value = savedUrl;
    }

    if (state.panelOpen) {
      loadYouTubeApi().catch(() => {});
    }

    window.addEventListener('pagehide', destroyPlayer);
    window.addEventListener('beforeunload', destroyPlayer);
  }

  function init() {
    bindEvents();
    updateUiVisibility();
    updateControlsState();
    updateSyncBadge();
  }

  window.LocalCastYouTube = {
    onTimerState(snapshot) {
      if (!snapshot) return;
      if (snapshot.strings && snapshot.strings.youtube) {
        applyLocalizedStrings(snapshot.strings.youtube);
      }
      const effectiveState = classifyTimerState(snapshot);
      applyTimerTransition(effectiveState);
    },
    onDisconnect() {
      destroyPlayer();
    },
    parseYouTubeUrl
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init, { once: true });
  } else {
    init();
  }
})();
''';
