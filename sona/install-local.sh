#!/usr/bin/env bash
# Install Holiday & Seasons Fun for just you on Sona. Run: sona/install-local.sh
# It appears in the menu under Games, and a small helper rings your
# reminders once a minute while Holiday & Seasons Fun is closed.
# To remove it: sona/install-local.sh remove
# Your reminders, scores and settings stay in ~/.local/share/SonaGroop/HolidaySeasonsFun.
set -euo pipefail
cd "$(dirname "$0")/.."
SHARE=${XDG_DATA_HOME:-$HOME/.local/share}
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
LINK=$SHARE/holiday-seasons-fun/app
if [ "${1:-}" = remove ]; then
  systemctl --user disable --now holiday-seasons-fun-reminders.timer 2>/dev/null || true
  rm -f "$UNITS/holiday-seasons-fun-reminders.service" "$UNITS/holiday-seasons-fun-reminders.timer"
  systemctl --user daemon-reload 2>/dev/null || true
  rm -f "$LINK" "$SHARE/applications/holiday-seasons-fun.desktop"
  echo "Holiday & Seasons Fun removed from the menu. Your reminders are kept."
  exit 0
fi
mkdir -p "$SHARE/holiday-seasons-fun" "$SHARE/applications" "$UNITS"
echo "Building Holiday & Seasons Fun..."
nix-build default.nix -o "$LINK" >/dev/null
sed "s|^Exec=.*|Exec=$LINK/bin/holiday-seasons-fun|" sona/holiday-seasons-fun.desktop > "$SHARE/applications/holiday-seasons-fun.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$SHARE/applications" 2>/dev/null || true
echo "Setting up the reminder helper..."
cat > "$UNITS/holiday-seasons-fun-reminders.service" <<UNIT
[Unit]
Description=Holiday & Seasons Fun reminders (rings reminders while Holiday & Seasons Fun is closed)

[Service]
Type=oneshot
Environment=PATH=/run/wrappers/bin:/run/current-system/sw/bin:/etc/profiles/per-user/%u/bin:%h/.nix-profile/bin:/usr/local/bin:/usr/bin:/bin
Environment=HOLIDAY_FUN_SOUND=$LINK/share/holiday-seasons-fun/sounds/reminder.wav
ExecStart=$LINK/bin/holiday-seasons-fun-reminders
UNIT
cat > "$UNITS/holiday-seasons-fun-reminders.timer" <<UNIT
[Unit]
Description=Check Holiday & Seasons Fun reminders once a minute

[Timer]
OnCalendar=*-*-* *:*:05
AccuracySec=5s
Persistent=false

[Install]
WantedBy=timers.target
UNIT
systemctl --user daemon-reload
systemctl --user enable --now holiday-seasons-fun-reminders.timer
echo "Holiday & Seasons Fun installed. Find it in the menu under Games."
