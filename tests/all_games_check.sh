#!/usr/bin/env bash
# Signs in, then starts all 15 games and all 15 Memory Matches in a private test setup (hidden display
# :89, stand-in for Linda, silent sound), presses keys in each for a while,
# then pauses and stops it. Checks that every game starts, plays and stops
# without the program closing. Pictures go to tests/shots/game-N.png.
# Run: nix-shell -p 'python3.withPackages(p:[p.pygobject3])' dbus xvfb pulseaudio xdotool imagemagick --run tests/all_games_check.sh
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
APP=${APP:-$HERE/result/bin/holiday-seasons-fun}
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
cleanup() { kill $G $FL $SPD $XVFB $PA 2>/dev/null; sleep 1; kill -9 $G 2>/dev/null; }
trap cleanup EXIT
pulseaudio -n --daemonize=no --exit-idle-time=-1 -L module-null-sink -L module-native-protocol-unix >/dev/null 2>&1 & PA=$!
python3 "$HERE/tests/fake_linda.py" "$LOG" & FL=$!
Xvfb :89 -screen 0 1280x1000x24 -nolisten tcp >/dev/null 2>&1 & XVFB=$!
mkdir -p "$T/bin"
for b in speech-dispatcher spd-say; do printf '#!/bin/sh\nexit 0\n' > "$T/bin/$b"; chmod +x "$T/bin/$b"; done
python3 "$HERE/tests/fake_speechd.py" "$T/run/speechd.sock" "$LOG" & SPD=$!
export PATH="$T/bin:$PATH" SPEECHD_ADDRESS="unix_socket:$T/run/speechd.sock"
[ "$(command -v speech-dispatcher)" = "$T/bin/speech-dispatcher" ] || { echo "Stand-in not found first, stopping."; exit 1; }
sleep 2
export DISPLAY=:89
k() { for key in "$@"; do xdotool key "$key"; sleep 0.35; done; }
"$APP" >"$T/app.log" 2>&1 & G=$!
sleep 5
k Return; sleep 1.2; xdotool type --delay 60 "Tester"; k Return; sleep 1; k Return; sleep 2.5   # make a player, no PIN
fail=0
alive() { kill -0 $G 2>/dev/null || { echo "The program closed during $1"; fail=1; }; }
play_now() {   # level menu -> level 1 -> start -> a few keys -> pause and stop
  k Return; sleep 1; k Return; sleep 2.5
  k Left Up Right Down Return; sleep 2   # one round only, so no game can end by itself
  import -window root "$SHOTS/game-$1.png"
  k s; k Escape; sleep 0.8; k Down Down Return; sleep 2.5
  k Escape; sleep 0.8                    # leave the "What next?" menu
}
k Down Down Down Down Return; sleep 1.5   # Holiday games
for i in 0 1 2 3 4 5 6 7 8 9 10; do
  for j in $(seq 1 $i); do k Down; done
  k Return; sleep 1; k Return; sleep 1   # the holiday, its own game
  play_now $i
  k Escape; sleep 1                      # back to the holiday games
  alive "game $i"
done
# Season games: the menu starts on the season it is now.
md=$((10#$(date +%m%d)))
if [ $md -ge 320 ] && [ $md -lt 621 ]; then f=0; elif [ $md -ge 621 ] && [ $md -lt 922 ]; then f=1; elif [ $md -ge 922 ] && [ $md -lt 1221 ]; then f=2; else f=3; fi
for j in $(seq 1 11); do k Down; done; k Return; sleep 1.5
for s in 0 1 2 3; do
  n=$(( (s - f + 5) % 5 ))
  for j in $(seq 1 $n); do k Down; done
  k Return; sleep 1; k Return; sleep 1
  play_now season-$s
  k Escape; sleep 1
  alive "season $s"
done
k Escape; sleep 1; k Escape; sleep 1.5   # back to the main menu
k Down Down Down Down Down Down Return; sleep 1.5   # Memory Match
for i in 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do
  for j in $(seq 1 $i); do k Down; done
  k Return; sleep 1; k Return; sleep 1; k Return; sleep 2.5
  k Return; sleep 1; k Right; sleep 0.6; k Return; sleep 2
  [ $i = 0 ] && import -window root "$SHOTS/memory.png"
  k Escape; sleep 0.8; k Down Down Return; sleep 2.5; k Escape; sleep 1
  alive "memory $i"
done
sleep 1; cleanup; trap - EXIT
n=$(grep -c "SAY: Game stopped" "$LOG")
echo "Games stopped cleanly: $n of 30"
[ "$n" = 30 ] || fail=1
for want in "Gift Catch, level 1" "Resolution Keeper, level 1" "Heart Catcher, level 1" "Rainbow Road, level 1" "Egg Hunt, level 1" "Breakfast in Bed, level 1" "Grill Master, level 1" "Fireworks Finale, level 1" "Trick or Treat Street, level 1" "Pass the Dishes, level 1" "Balloon Party, level 1" "Puddle Jump, level 1" "Fishing Trip, level 1" "Leaf Rake, level 1" "Sled Run, level 1" "Christmas Memory Match, level 1" "Winter Memory Match, level 1" "Party Memory Match, level 1" "Halloween Memory Match, level 1"; do
  grep -q "SAY: .*$want" "$LOG" && echo "ok: $want" || { echo "MISSING: $want"; fail=1; }
done
[ $fail = 0 ] && echo "All games check passed." || { echo "All games check failed. Program output:"; tail -20 "$T/app.log"; grep "SAY" "$LOG" | tail -30; }
exit $fail
