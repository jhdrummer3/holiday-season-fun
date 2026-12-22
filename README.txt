Holiday Season Fun v1.1.0
A talking calendar with reminders, a game for every holiday and season,
and Memory Match for each, with 60 levels in every game
for Windows (NVDA), Linux and Sona (Linda or Orca), and Android (TalkBack)
Made with NVGT (NonVisual Gaming Toolkit)
Primary owners: Joshua Hildebrand and Carol Weeks

WHAT IT DOES
------------
- Sign in: each player picks their name (and a PIN if they want one).
  Reminders, settings, open levels and best scores are saved for each
  player. Player in the main menu shows your progress, signs you out or
  switches player, and sets your PIN.
- Says the date, the time, the season, the next holiday and your reminders
  for today.
- A calendar you can walk through by ear, a day, a week or a month at a time.
  Holidays sparkle and days with reminders ring a little bell.
- Reminders: pick the words or type your own, then the day, the time or
  "all day", how often (once, every day, week, month or year), and whether
  to warn you early (5 minutes up to 1 day before). A chime plays and the
  reminder is spoken. Snooze for 10 minutes or 1 hour.
- On Linux and Sona, reminders ring even while Holiday Season Fun is closed: a
  chime, a spoken message and a pop-up note. On Windows and Android, keep
  Holiday Season Fun open for reminders to ring.
- 23 holidays, each with its date for any year (Easter and Thanksgiving
  too), a few words about it, and its game.

GOOGLE CALENDAR
New in 1.1.0. Choose Google Calendar in the main menu to merge your Google
Calendar events into Holiday Season Fun. No Google sign-in is needed.
1. On a computer, open calendar.google.com in a web browser.
2. Open Settings. Under Settings for my calendars, choose your calendar,
   then Integrate calendar.
3. Copy the Secret address in iCal format. It ends in basic.ics. Keep it
   private: anyone with it can read your calendar.
4. In Holiday Season Fun choose Google Calendar, then Paste my Google
   Calendar address. If you copied it, it is used right away. You can also
   press Control V in the typing field.
Your events show on the calendar and ring like reminders. Holiday Season
Fun merges again when you sign in and every 30 minutes while it is open.
Events changed or deleted in Google change or go away here too. If you
change or delete a Google event in Holiday Season Fun, it stays the way you
left it. You can turn ringing off (the events just show), choose how early
new events warn you, or stop merging and remove them all.
Also there:
- Merge a calendar file (.ics) from Downloads, Desktop or Documents, for
  example from Google Calendar's Settings, Import and export, Export. These
  events are added once and do not update.
- Save my reminders for Google Calendar to import: writes
  holiday-season-fun-reminders.ics to your Desktop. In Google Calendar on
  the web, Settings, Import and export, import that file.
Merging is one way, from Google into Holiday Season Fun; it never changes
your Google Calendar. Repeating events are filled in 120 days ahead.

THE GAMES
---------
Every game uses the arrow keys and Enter (swipes and a double tap on a
phone). S says the score. Escape pauses, and lets you stop.

60 LEVELS IN EVERY GAME: level 1 is gentle, and each level is a little
faster, longer or trickier (more spots, shorter time, more decoys, longer
orders, bigger gardens). Each level says its goal before you start. Reach
the goal to pass and open the next level. Your best score on every level
is saved.

- Christmas, Gift Catch: presents fall on the left, middle or right. Move
  under them with Left and Right. Stay away from lumps of coal. One minute.
- New Year's, Resolution Keeper: keep your resolution from January to
  December. Right says yes to good habits, Left says no thanks to
  temptations. Three slips and it is broken. Finish for a midnight surprise.
- Valentine's Day, Heart Catcher: hearts float past from side to side.
  Press Enter as one passes in front of you. Golden hearts are worth 3;
  let broken hearts go by. How many hearts can you get in 45 seconds?
- St. Patrick's Day, Rainbow Road: get to the gold at the end of the
  rainbow. A jig plays on the safe side of each step; press Left or Right.
  Seven colors, three steps each, three shamrock leaves.
- Easter, Egg Hunt: find 6 eggs (and a golden one) in a garden 9 steps by
  9. The nearest egg peeps: louder when close, higher when ahead, lower
  when behind. Arrows walk, Enter looks in the grass.
- Mother's Day, Breakfast in Bed: listen to Mom's order and make it in the
  same order. Left flowers, Up toast, Right eggs, Down juice. It grows
  by one each round.
- Father's Day, Grill Master: three grills. When one dings, press its arrow
  (Left, Up for the middle, Right) to flip, then again to serve. Too late
  and it burns.
- Fourth of July, Fireworks Finale: a rocket whistles up on the left,
  middle or right. Press its arrow just as it reaches the top for a big
  boom. 25 rockets.
- Halloween, Trick or Treat Street: a music box means a friendly house,
  press Up to knock for candy. A creaky house is haunted, press Right to
  walk past. Press Down to hide from ghosts.
- Thanksgiving, Pass the Dishes: Grandma (Left), Uncle Ray (Up) and Cousin
  Jo (Right) ask for dishes. Pass each one to the right person, fast.
- Every other holiday, birthday or day, Balloon Party: Up pumps a balloon,
  a point for each pump. Enter ties it off to keep the points. Every
  balloon pops at a different size.

SEASON GAMES
- Spring, Puddle Jump: puddles drip toward you, press Up to jump just
  before them; from level 8, branches rustle, press Down to duck.
- Summer, Fishing Trip: Enter casts. Ignore the little nibbles; when a fish
  really bites, with a splash and the reel clicking, press Enter fast.
- Fall, Leaf Rake: leaf piles rustle in 3 to 5 spots. Move with Left and
  Right and press Enter to rake a pile before the wind blows it away.
- Winter, Sled Run: steer between 3 lanes with Left and Right. Dodge the
  trees whooshing toward you and grab the ringing flags.

MEMORY MATCH
Every holiday and every season has its own Memory Match, each with 60
levels: from 3 pairs up to 14. Move from card to card with the arrows and
press Enter to turn one over: you hear its name and its own bell note.
Match all the pairs before you run out of turns.

KEYS
----
Menus: arrows to move, Enter to choose, Escape to go back. S says the date
and time.
Calendar: Left and Right a day, Up and Down a week, Page Up and Page Down a
month, Home for today, Enter opens the day, S or Space says the whole day,
F1 for help.
Phones: swipe to move, double tap to choose, Back to go back, tap and hold
to hear the date and time. Pause TalkBack to play the games, so swipes
reach the game. A three-finger double tap chooses where speech goes.

WHERE THINGS ARE KEPT
---------------------
Everything is in the app folder, one folder for each player:
Linux: ~/.local/share/SonaGroop/HolidaySeasonFun/players/NAME
Windows: %APPDATA%\SonaGroop\HolidaySeasonFun\players\NAME
reminders.txt (one reminder per line), progress.txt (levels and best
scores) and settings.cfg are plain text. players.txt lists the players; a
PIN is kept only as a check code, never as the PIN itself. A PIN keeps
family members out of each other's games and reminders; it is not strong
security.

INSTALL ON SONA OR LINUX
------------------------
From this folder: sona/install-local.sh
It adds Holiday Season Fun to the menu under Games, and starts the reminder helper (a systemd user timer that checks
once a minute). To remove it: sona/install-local.sh remove
Your reminders stay.

BUILD
-----
Sounds: nix-shell -p 'python3.withPackages(p: [p.numpy])' --run 'python3 tools/generate_sounds.py'
Every sound is made from scratch: uncompressed 24-bit, 48,000 Hz WAV.
Tests: nvgt tests/test_dates.nvgt and nvgt tests/test_google.nvgt
Linux: nvgt -c -plinux holiday_season_fun.nvgt, then nix-build
Windows: nvgt -c -pwindows holiday_season_fun.nvgt
Android: nvgt -c -pandroid holiday_season_fun.nvgt

License: GNU Affero General Public License 3 or later, see LICENSE.
