#!/usr/bin/env bash
# Plays Holiday Season Fun in a private test setup: its own runtime folder, home,
# D-Bus session, hidden display (Xvfb :88), silent sound server and a
# stand-in for Linda. Nothing reaches your screen, speakers or the screen
# reader you are using.
# It makes a player and signs in, rings a reminder, walks the calendar,
# adds a reminder, plays a holiday game and Memory Match, looks at the
# saved progress, and saves pictures in tests/shots/.
# Run: nix-shell -p 'python3.withPackages(p:[p.pygobject3])' dbus xvfb pulseaudio xdotool xclip imagemagick --run tests/linux_check.sh
# It tests result/bin/holiday-season-fun, so run nix-build first.
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
APP=${APP:-$HERE/result/bin/holiday-season-fun}
if [ -z "${HF_PRIVATE:-}" ]; then
  T=$(mktemp -d /tmp/hftest.XXXX); mkdir -p "$T/run" "$T/home"; chmod 700 "$T/run"
  unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
  HF_PRIVATE=1 XDG_RUNTIME_DIR="$T/run" HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" \
    APP="$APP" T="$T" HERE="$HERE" dbus-run-session -- "$0"; rc=$?
  rm -rf "$T"; exit $rc
fi
case "$XDG_RUNTIME_DIR" in /tmp/hftest.*) ;; *) echo "Not in the private setup, stopping."; exit 1;; esac
SHOTS=$HERE/tests/shots; mkdir -p "$SHOTS"
LOG=$T/spoken.txt; : > "$LOG"
printf 'pcm.!default { type null }\n' > "$T/asound.conf"; export ALSA_CONFIG_PATH=$T/asound.conf
G=""; FL=""; SPD=""; XVFB=""; PA=""
# Stops only the process numbers this test started, even if it ends early.
cleanup() { kill $G $FL $SPD $XVFB $PA ${CLIP:-} 2>/dev/null; sleep 1; kill -9 $G 2>/dev/null; }
trap cleanup EXIT
pulseaudio -n --daemonize=no --exit-idle-time=-1 -L module-null-sink -L module-native-protocol-unix >/dev/null 2>&1 & PA=$!
python3 "$HERE/tests/fake_linda.py" "$LOG" & FL=$!
Xvfb :88 -screen 0 1280x1000x24 -nolisten tcp >/dev/null 2>&1 & XVFB=$!
mkdir -p "$T/bin"
for b in speech-dispatcher spd-say; do printf '#!/bin/sh\nexit 0\n' > "$T/bin/$b"; chmod +x "$T/bin/$b"; done
python3 "$HERE/tests/fake_speechd.py" "$T/run/speechd.sock" "$LOG" & SPD=$!
export PATH="$T/bin:$PATH" SPEECHD_ADDRESS="unix_socket:$T/run/speechd.sock"
[ "$(command -v speech-dispatcher)" = "$T/bin/speech-dispatcher" ] || { echo "Stand-in not found first, stopping."; exit 1; }
# A reminder that is due right now, saved before sign in: the first player
# gets it, and it rings.
D=$XDG_DATA_HOME/SonaGroop/HolidaySeasonFun; mkdir -p "$D"
printf '1\t%s\t%s\tonce\t0\t0\t0\tTest bell\n' "$(date +%F)" "$(date +%H:%M)" > "$D/reminders.txt"
# A calendar file in Downloads, as Google Calendar's Export gives.
mkdir -p "$HOME/Downloads" "$HOME/Desktop"
printf 'BEGIN:VCALENDAR\r\nBEGIN:VEVENT\r\nUID:a@google.com\r\nDTSTART:%sT180000\r\nSUMMARY:Choir practice\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n' "$(date -d tomorrow +%Y%m%d)" > "$HOME/Downloads/calendar.ics"
sleep 2
export DISPLAY=:88
# A public Google calendar address on the clipboard (the US holidays one).
echo -n "https://calendar.google.com/calendar/ical/en.usa%23holiday%40group.v.calendar.google.com/public/basic.ics" | xclip -quiet -selection clipboard & CLIP=$!
k() { for key in "$@"; do xdotool key "$key"; sleep 0.5; done; }
"$APP" >"$T/app.log" 2>&1 & G=$!
sleep 5
import -window root "$SHOTS/0-welcome.png"
k Return; sleep 1.5                                  # Make my player
xdotool type --delay 80 "Tester"; sleep 0.5; k Return; sleep 1.5
k Return; sleep 2.5                                  # No PIN
import -window root "$SHOTS/1-reminder.png"
k Return; sleep 1.5                                  # Got it
import -window root "$SHOTS/2-main.png"
k Down Return; sleep 1.5                             # Calendar
k Right Right Down Next; sleep 1
import -window root "$SHOTS/3-calendar.png"
k Return; sleep 1.5                                  # the day menu
import -window root "$SHOTS/4-day.png"
k Escape; sleep 1; k Escape; sleep 1.5               # back to the main menu
k Down Down Return; sleep 1                          # Add a reminder
k Down Return; sleep 1                               # Take my medicine
k Down Return; sleep 1.5                             # In 10 minutes
k Down Down Down Return; sleep 1.5                   # Upcoming reminders
import -window root "$SHOTS/5-upcoming.png"
k Escape; sleep 1
k Down Down Down Down Return; sleep 1.5              # Holiday games
import -window root "$SHOTS/6-games.png"
k Return; sleep 1; k Return; sleep 1.5               # the soonest holiday, its own game
import -window root "$SHOTS/6b-levels.png"
k Return; sleep 1.5; k Return; sleep 3               # level 1, start
for i in 1 2 3 4 5 6; do k Left; sleep 0.6; k Right; sleep 0.6; done
import -window root "$SHOTS/7-game.png"
k s; sleep 0.5
k Escape; sleep 1; k Down Down Return; sleep 2.5     # pause, stop
k Escape; sleep 1; k Escape; sleep 1; k Escape; sleep 1.5   # back to the main menu
k Down Down Down Down Down Down Return; sleep 1.5    # Memory Match
k Return; sleep 1.5; k Return; sleep 1.5; k Return; sleep 3   # Christmas Memory Match, level 1, start
k Return; sleep 1.2; k Right; sleep 0.8; k Return; sleep 2
k Down; sleep 0.8; k Return; sleep 1.2
import -window root "$SHOTS/8-memory.png"
k Escape; sleep 1; k Down Down Return; sleep 2.5     # pause, stop
k Escape; sleep 1; k Escape; sleep 1.5
k Down Down Down Down Down Down Down Down Down Return; sleep 1.5   # Player
k Return; sleep 1.5                                  # My progress
import -window root "$SHOTS/9-progress.png"
k Escape; sleep 1; k Escape; sleep 1
k Down Down Down Down Down Down Down Return; sleep 1.5   # Holidays this year
import -window root "$SHOTS/10-holidays.png"
k Escape; sleep 1
k Down Down Down Down Down Down Down Down Return; sleep 1.5   # Google Calendar
import -window root "$SHOTS/11-google.png"
k Down Down Return; sleep 1.5                        # Merge a calendar file
k Return; sleep 2                                    # the file in Downloads
k Down Down Down Return; sleep 1.5                   # Save my reminders for Google
k Return; sleep 1.5                                  # Paste my Google Calendar address
k Return; sleep 8                                    # use the address I copied
import -window root "$SHOTS/12-google-merged.png"
k Escape; sleep 1
sleep 1; cleanup; trap - EXIT
fail=0
for want in "Welcome to Holiday Season Fun" "Signed in as Tester" "evening, Tester\|morning, Tester\|afternoon, Tester" "Reminder: Test bell" "Calendar. Left and Right" "Saved. Take my medicine" "Upcoming reminders" "Choose a level" "level 1. Goal" "Level 1. Get ready" "Game stopped" "Memory Match, level 1" "Row 1, card 2" "Tester's progress" "Holidays, soonest first" "Google Calendar. Not merged" "Merged the file. 1 new" "Saved 2 reminders to" "You copied a calendar address" "Merged with Google Calendar. [0-9]* new"; do
  grep -q "SAY: .*$want" "$LOG" && echo "ok: $want" || { echo "MISSING: $want"; fail=1; }
done
P=$D/players/Tester; grep -q "Test bell" "$P/reminders.txt" && grep -q "Take my medicine" "$P/reminders.txt" && grep -q "played.memory_gifts=1" "$P/progress.txt" && grep -q "^Tester" "$D/players.txt" && grep -q "Choir practice" "$P/reminders.txt" && grep -q "Christmas Day" "$P/reminders.txt" && grep -q "BEGIN:VEVENT" "$HOME/Desktop/holiday-season-fun-reminders.ics" && echo "ok: player, reminders and progress saved" || { echo "MISSING: saved reminders"; fail=1; }
[ $fail = 0 ] && echo "Holiday Season Fun check passed. Pictures are in tests/shots." || { echo "Holiday Season Fun check failed. Heard:"; grep -v INTERRUPT "$LOG" | sed -n "/Memory Match, for every/,/Row 1, card 2/p" | head -30; echo "Program output:"; tail -20 "$T/app.log"; }
exit $fail
