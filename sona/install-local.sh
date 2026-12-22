#!/usr/bin/env bash
# Install Holiday Season Fun for just you on Sona. Run: sona/install-local.sh
# It appears in the menu under Games, and a small helper rings your
# reminders once a minute while Holiday Season Fun is closed.
# To remove it: sona/install-local.sh remove
# Your reminders, scores and settings stay in ~/.local/share/SonaGroop/HolidaySeasonFun.
set -euo pipefail
cd "$(dirname "$0")/.."
SHARE=${XDG_DATA_HOME:-$HOME/.local/share}
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
LINK=$SHARE/holiday-season-fun/app
if [ "${1:-}" = remove ]; then
  systemctl --user disable --now holiday-season-fun-reminders.timer 2>/dev/null || true
  rm -f "$UNITS/holiday-season-fun-reminders.service" "$UNITS/holiday-season-fun-reminders.timer"
  systemctl --user daemon-reload 2>/dev/null || true
  rm -f "$LINK" "$SHARE/applications/holiday-season-fun.desktop"
  echo "Holiday Season Fun removed from the menu. Your reminders are kept."
  exit 0
fi
mkdir -p "$SHARE/holiday-season-fun" "$SHARE/applications" "$UNITS"
echo "Building Holiday Season Fun..."
nix-build default.nix -o "$LINK" >/dev/null
sed "s|^Exec=.*|Exec=$LINK/bin/holiday-season-fun|" sona/holiday-season-fun.desktop > "$SHARE/applications/holiday-season-fun.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$SHARE/applications" 2>/dev/null || true
echo "Setting up the reminder helper..."
cat > "$UNITS/holiday-season-fun-reminders.service" <<UNIT
[Unit]
Description=Holiday Season Fun reminders (rings reminders while Holiday Season Fun is closed)

[Service]
Type=oneshot
Environment=PATH=/run/wrappers/bin:/run/current-system/sw/bin:/etc/profiles/per-user/%u/bin:%h/.nix-profile/bin:/usr/local/bin:/usr/bin:/bin
Environment=HOLIDAY_FUN_SOUND=$LINK/share/holiday-season-fun/sounds/reminder.wav
ExecStart=$LINK/bin/holiday-season-fun-reminders
UNIT
cat > "$UNITS/holiday-season-fun-reminders.timer" <<UNIT
[Unit]
Description=Check Holiday Season Fun reminders once a minute

[Timer]
OnCalendar=*-*-* *:*:05
AccuracySec=5s
Persistent=false

[Install]
WantedBy=timers.target
UNIT
systemctl --user daemon-reload
systemctl --user enable --now holiday-season-fun-reminders.timer
echo "Holiday Season Fun installed. Find it in the menu under Games."
