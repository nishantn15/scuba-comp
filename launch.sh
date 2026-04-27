#!/data/data/com.termux/files/usr/bin/bash
# One-tap launcher for the SK-8 scuba compass demo.
#
# Run with:    bash /sdcard/Download/scuba-compass/launch.sh
#
# Starts a local HTTP server on port 8000 (so the browser treats the page as a
# secure context, which the compass sensors require) and opens the URL in your
# default browser. Adds a cache-busting query string so you always load fresh.

set -e
PORT=8000
DIR="/sdcard/Download/scuba-compass"

cd "$DIR"

# If something is already on the port, reuse it.
if curl -sf -o /dev/null "http://127.0.0.1:$PORT/index.html"; then
  echo "Server already running on :$PORT — opening browser…"
else
  echo "Starting server in $DIR on :$PORT …"
  # nohup so it survives this shell, redirect log so it doesn't spam.
  nohup python3 -m http.server "$PORT" >/tmp/scuba-compass.log 2>&1 &
  sleep 1
fi

URL="http://127.0.0.1:$PORT/?v=$(date +%s)"
echo "Open: $URL"
termux-open-url "$URL" 2>/dev/null || \
  am start -a android.intent.action.VIEW -d "$URL" >/dev/null 2>&1 || \
  echo "(open the URL above manually)"
