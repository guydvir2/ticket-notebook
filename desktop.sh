#!/usr/bin/env bash
# Desktop icon for Ticket Notebook (Linux).
#   bash desktop.sh         create the icon (run once)
#   bash desktop.sh start   start the app if needed and open it
#   bash desktop.sh stop    stop the app
set -eu

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
PORT="${TN_PORT:-8080}"
URL="http://localhost:$PORT"

up() {
    python3 -c 'import sys, urllib.request as u
o = u.build_opener(u.ProxyHandler({}))
sys.exit(0 if o.open(sys.argv[1], timeout=1).headers["Server"].startswith("TicketNotebook") else 1)' "$URL" 2>/dev/null
}

fail() {
    echo "$1" >&2
    command -v notify-send >/dev/null && notify-send "Ticket Notebook" "$1" || true
    exit 1
}

open_window() {
    for b in google-chrome chromium chromium-browser brave-browser microsoft-edge; do
        if command -v "$b" >/dev/null; then
            nohup "$b" --app="$URL" >/dev/null 2>&1 &
            return
        fi
    done
    xdg-open "$URL"
}

case "${1:-install}" in
start)
    if ! up; then
        cd "$DIR"
        nohup python3 "$DIR/app.py" >"$DIR/app.log" 2>&1 &
        for _ in $(seq 50); do up && break; sleep 0.2; done
        up || fail "Could not start. See $DIR/app.log"
    fi
    open_window
    ;;
stop)
    pkill -f "$DIR/app.py" && echo "Stopped." || echo "Not running."
    ;;
install)
    APPS="$HOME/.local/share/applications"
    DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
    mkdir -p "$APPS" "$DESK"
    cat >"$APPS/ticket-notebook.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Ticket Notebook
Exec=bash "$DIR/desktop.sh" start
Icon=$DIR/icon-512.png
Terminal=false
Categories=Utility;
Actions=stop;

[Desktop Action stop]
Name=Stop the app
Exec=bash "$DIR/desktop.sh" stop
DESKTOP
    cp "$APPS/ticket-notebook.desktop" "$DESK/"
    chmod +x "$DESK/ticket-notebook.desktop"
    gio set "$DESK/ticket-notebook.desktop" metadata::trusted true 2>/dev/null || true
    echo "Icon created. If it looks locked: right-click it > Allow Launching."
    ;;
*)
    echo "Use: bash desktop.sh [install|start|stop]" >&2
    exit 1
    ;;
esac
