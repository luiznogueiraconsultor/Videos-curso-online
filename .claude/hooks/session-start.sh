#!/bin/bash
# SessionStart hook — provisions the environment for the vendored
# video-use (Python/ffmpeg) and hyperframes (Node) skills.
# Idempotent and best-effort: never fails session start, only warns.
set -uo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

REPO_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
log() { echo "[session-start] $*"; }

# --- 1. ffmpeg / ffprobe ---------------------------------------------------
if command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1; then
  log "ffmpeg/ffprobe already on PATH, skipping install"
else
  log "ffmpeg not found, installing..."
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq || log "warning: apt-get update failed, continuing anyway"
    # Pull in the VA-API / libcaca runtime deps up front — on this base image
    # ffmpeg's own package can land unpacked-but-broken without them.
    apt-get install -y -qq --no-install-recommends \
      libva2 libcaca0 libva-drm2 libva-x11-2 ffmpeg \
      || log "warning: ffmpeg apt-get install reported errors, attempting --fix-broken"
    apt --fix-broken install -y -qq || log "warning: apt --fix-broken install failed"
  else
    log "warning: no apt-get available, cannot install ffmpeg automatically"
  fi

  if command -v ffmpeg >/dev/null 2>&1; then
    log "ffmpeg installed OK: $(ffmpeg -version | head -1)"
  else
    log "warning: ffmpeg still missing after install attempt — video-use will not work"
  fi
fi

# --- 2. video-use Python deps (uv sync / pip install -e .) -----------------
VIDEO_USE_DIR="$REPO_DIR/.claude/skills/video-use"
if [ -d "$VIDEO_USE_DIR" ]; then
  if [ -d "$VIDEO_USE_DIR/.venv" ] && [ -f "$VIDEO_USE_DIR/.venv/.deps_ok" ]; then
    log "video-use Python deps already installed, skipping"
  else
    log "installing video-use Python deps..."
    (
      cd "$VIDEO_USE_DIR" || exit 1
      if command -v uv >/dev/null 2>&1; then
        uv sync && touch .venv/.deps_ok
      elif command -v pip >/dev/null 2>&1 || command -v pip3 >/dev/null 2>&1; then
        (command -v pip3 >/dev/null 2>&1 && pip3 install -e . || pip install -e .)
      else
        log "warning: neither uv nor pip found, cannot install video-use deps"
      fi
    ) || log "warning: video-use dependency install reported errors"
  fi
else
  log "warning: $VIDEO_USE_DIR not found, skipping video-use setup"
fi

# --- 3. hyperframes (Node/npx) ----------------------------------------------
# No persistent install needed: video-use invokes it lazily per animation
# slot via `npx --yes hyperframes ...`. We only sanity-check Node is present.
# NOTE: a *plain* `npx --yes hyperframes <cmd>` can fail in sandboxes whose
# egress proxy blocks raw (non-proxied) downloads, because hyperframes'
# onnxruntime-node dependency's postinstall script fetches its binary
# directly instead of through HTTPS_PROXY. onnxruntime is only used for
# hyperframes' local Whisper transcription, which this project does not use
# (video-use transcribes via ElevenLabs Scribe instead). If a slot ever needs
# a clean hyperframes install, use `npm install hyperframes --ignore-scripts`
# to skip that postinstall rather than plain `npx hyperframes`.
if command -v node >/dev/null 2>&1; then
  log "node found: $(node --version)"
else
  log "warning: node not found — HyperFrames animation rendering will not work"
fi

# --- 4. env hints ------------------------------------------------------------
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  # Prevent `hyperframes init` from installing its skill catalog globally
  # into $HOME on every session (this repo already vendors the skills it needs
  # under .claude/skills/).
  echo 'export HYPERFRAMES_SKIP_SKILLS=1' >> "$CLAUDE_ENV_FILE"
fi

if [ ! -f "$VIDEO_USE_DIR/.env" ]; then
  log "note: $VIDEO_USE_DIR/.env is missing — transcription needs ELEVENLABS_API_KEY (see .env.example)"
fi

log "done"
exit 0
