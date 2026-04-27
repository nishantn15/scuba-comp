#!/data/data/com.termux/files/usr/bin/bash
# SK-8 scuba compass — launcher / publisher.
#
#   bash launch.sh           # start local server + open browser
#   bash launch.sh publish   # sync play files → publish/, commit, push to Pages
#   bash launch.sh publish "your commit message"
#
# Layout:
#   /sdcard/Download/scuba-compass/         ← play copy (you edit here)
#   ├── index.html · README.md · launch.sh
#   └── publish/                            ← git working tree → GitHub Pages
#       ├── .git/ · index.html · README.md · launch.sh

set -e
DIR="/sdcard/Download/scuba-compass"
PUBLISH="$DIR/publish"
PORT=8000

cmd_serve() {
  cd "$DIR"
  if curl -sf -o /dev/null "http://127.0.0.1:$PORT/index.html"; then
    echo "Server already running on :$PORT — opening browser…"
  else
    echo "Starting server in $DIR on :$PORT …"
    nohup python3 -m http.server "$PORT" >/tmp/scuba-compass.log 2>&1 &
    sleep 1
  fi
  local URL="http://127.0.0.1:$PORT/?v=$(date +%s)"
  echo "Open: $URL"
  termux-open-url "$URL" 2>/dev/null || \
    am start -a android.intent.action.VIEW -d "$URL" >/dev/null 2>&1 || \
    echo "(open the URL above manually)"
}

cmd_publish() {
  if [ ! -d "$PUBLISH/.git" ]; then
    echo "ERR: $PUBLISH is not a git working tree." >&2
    exit 1
  fi
  cp "$DIR/index.html" "$PUBLISH/index.html"
  cp "$DIR/README.md"  "$PUBLISH/README.md"
  cp "$DIR/launch.sh"  "$PUBLISH/launch.sh"
  cd "$PUBLISH"
  git add -A
  if git diff --cached --quiet; then
    echo "Already up-to-date with publish/. Nothing to push."
    echo "Live: https://nishantn15.github.io/scuba-comp/"
    return 0
  fi
  local MSG="${1:-Update $(date +%Y-%m-%d\ %H:%M)}"
  git -c commit.gpgsign=false commit -m "$MSG"
  git push
  echo
  echo "Pushed.  Pages will rebuild in ~30 s."
  echo "Live: https://nishantn15.github.io/scuba-comp/"
}

case "${1:-}" in
  publish) shift; cmd_publish "$@" ;;
  ""|serve) cmd_serve ;;
  -h|--help|help)
    sed -n '2,12p' "$0"
    ;;
  *) echo "Unknown command: $1"; echo "Try: bash launch.sh [publish|serve|help]"; exit 2 ;;
esac
