#!/bin/bash
# ─── the cure :: glitch overlay ──────────────────────
# Opens the lyric overlay in Chrome ONCE.
# The HTML itself loops the chorus every N minutes.
# ──────────────────────────────────────────────────────

HTML_PATH="$(pwd)/cure-glitch.html"
WIN_PATH=$(wslpath -w "$HTML_PATH")

CHROME="/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"
if [ ! -f "$CHROME" ]; then
  CHROME="/mnt/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
fi

if [ ! -f "$CHROME" ]; then
  echo "❌ Chrome not found. Edit CHROME path in this script."
  exit 1
fi

if [ ! -f "$HTML_PATH" ]; then
  echo "❌ cure-glitch.html not found at: $HTML_PATH"
  exit 1
fi

echo "🩷 the cure :: opening overlay..."
echo "   set transparency in WindowTop now."
echo ""

"$CHROME" \
  --new-window \
  --start-fullscreen \
  --app="file:///$WIN_PATH" \
  --force-dark-mode \
  --enable-features=WebContentsForceDark \
  --default-background-color=00000000 \
  --disable-features=TranslateUI \
  >/dev/null 2>&1 &

echo "✓ overlay launched. happy filming 🎬"