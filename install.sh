#!/usr/bin/env bash
set -euo pipefail

[ -f "$0" ] && chmod +x "$0" 2>/dev/null || true

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
UNIT_DIR="$HOME/.config/systemd/user"
SERVICE_NAME="otd-osu-watch.service"

mkdir -p "$BIN_DIR" "$UNIT_DIR"

if [ -f "$SCRIPT_DIR/otd-osu-watch" ]; then
  install -m 0755 "$SCRIPT_DIR/otd-osu-watch" "$BIN_DIR/otd-osu-watch"
else
  cat > "$BIN_DIR/otd-osu-watch" <<'EOF'
#!/usr/bin/env bash
SERVICE="opentabletdriver"
was_running=0

while true; do
  if pgrep -f '[o]su!\.exe' >/dev/null 2>&1; then
    if [ "$was_running" -eq 0 ]; then
      systemctl --user start "$SERVICE"
      was_running=1
    fi
  else
    if [ "$was_running" -eq 1 ]; then
      systemctl --user is-active --quiet "$SERVICE" && systemctl --user stop "$SERVICE"
      was_running=0
    fi
  fi
  sleep 2
done
EOF
  chmod 0755 "$BIN_DIR/otd-osu-watch"
fi

if [ -f "$SCRIPT_DIR/$SERVICE_NAME" ]; then
  install -m 0644 "$SCRIPT_DIR/$SERVICE_NAME" "$UNIT_DIR/$SERVICE_NAME"
else
  cat > "$UNIT_DIR/$SERVICE_NAME" <<'EOF'
[Unit]
Description=Auto-toggle OpenTabletDriver for osu!.exe
After=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.local/bin/otd-osu-watch
Restart=on-failure
RestartSec=3

[Install]
WantedBy=graphical-session.target
EOF
fi

systemctl --user daemon-reload
systemctl --user enable --now "$SERVICE_NAME"

test -x "$BIN_DIR/otd-osu-watch"
test -f "$UNIT_DIR/$SERVICE_NAME"
echo "Installed to $BIN_DIR/otd-osu-watch and $UNIT_DIR/$SERVICE_NAME"