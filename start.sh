#!/usr/bin/env bash
# Start the FAANGrind mirror and open it in the browser.
# Used by the Windows desktop shortcut (via wsl.exe); also works from a WSL shell.
# Close the window (or press Ctrl+C) to stop the server.

cd "$(dirname "$0")" || exit 1
PORT="${1:-3000}"
URL="http://localhost:$PORT"

PY=python3
[ -x .venv/bin/python ] && PY=.venv/bin/python

open_browser() {
  if command -v explorer.exe >/dev/null 2>&1; then
    (cd /mnt/c 2>/dev/null; explorer.exe "$URL" >/dev/null 2>&1)
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$URL" >/dev/null 2>&1
  fi
}

port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; }

if port_open; then
  echo "Server already running at $URL - opening browser."
  open_browser
  sleep 2
  exit 0
fi

"$PY" serve.py "$PORT" &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT INT TERM

for _ in $(seq 1 50); do
  port_open && break
  kill -0 $SERVER 2>/dev/null || { echo "Server failed to start."; read -rp "Press Enter to close..."; exit 1; }
  sleep 0.2
done

open_browser
echo "Close this window or press Ctrl+C to stop the server."
wait $SERVER
