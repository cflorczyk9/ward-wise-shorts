#!/bin/bash
# One-step setup for Ward Wise Shorts on a Mac. Safe to run again: it skips what is already there.
# From anywhere, paste this into Terminal:
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/cflorczyk9/ward-wise-shorts/main/setup.sh)"
# Or, inside the project folder:  ./setup.sh
set -euo pipefail

REPO_URL="https://github.com/cflorczyk9/ward-wise-shorts.git"
DEST="${WWS_DIR:-$HOME/ward-wise-shorts}"   # where the project goes when it is not already here

step() { printf '\n==> %s\n' "$1"; }
fail() { printf '\nSetup stopped: %s\n' "$1" >&2; exit 1; }

[ "$(uname)" = "Darwin" ] || fail "this setup is for Mac only."

# 1. Homebrew, the Mac installer the other tools come from.
step "Checking Homebrew"
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && eval "$("$b" shellenv)" && break
done
if ! command -v brew >/dev/null; then
  echo "Installing Homebrew. It may ask for your Mac password."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
  command -v brew >/dev/null || fail "Homebrew did not install. Open https://brew.sh and follow the steps, then run this again."
fi

# 2. The tools: git, Python, Node, ffmpeg, uv.
step "Installing tools (git, Python, Node, ffmpeg, uv)"
need=()
command -v git     >/dev/null || need+=(git)
command -v python3 >/dev/null || need+=(python)
command -v ffmpeg  >/dev/null || need+=(ffmpeg)
command -v uv      >/dev/null || need+=(uv)
if ! command -v node >/dev/null || [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 18 ]; then
  need+=(node)
fi
if [ ${#need[@]} -gt 0 ]; then brew install "${need[@]}"; else echo "All tools already installed."; fi

# 3. The project itself.
step "Getting the project"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$HERE" ] && [ -f "$HERE/renderer/make_video.sh" ]; then
  ROOT="$HERE"
elif [ -f "$DEST/renderer/make_video.sh" ]; then
  ROOT="$DEST"; echo "Already downloaded at $ROOT"
else
  git clone "$REPO_URL" "$DEST"; ROOT="$DEST"
fi
cd "$ROOT"

# 4. The renderer and its hidden Chrome.
step "Setting up the video maker"
(cd renderer && npm install --no-fund --no-audit && npx playwright install chromium)

# 5. The song.
step "Downloading the song"
music/get_music.sh

# 6. The AI voice (downloads the voice model once, a few hundred MB).
step "Downloading the AI voice"
uv run --python 3.12 --with kokoro --with soundfile --with "misaki[en]" python -c "
from kokoro import KPipeline
p = KPipeline(lang_code='a', repo_id='hexgrad/Kokoro-82M')
for _ in p('Ready.', voice='af_heart'): pass
print('Voice ready.')"

printf '\nReady. The project is in %s\n' "$ROOT"
printf 'To make the sample video, run:\n  cd "%s" && renderer/make_video.sh episodes/walking-safety.json\n' "$ROOT"
printf 'To make a new episode, open the folder in Claude Code and paste in PROMPT.md.\n'
