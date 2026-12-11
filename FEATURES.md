# DayLog — Features

The full list of what the app does. For a short overview see [README.md](./README.md); for
internals see [DOCS.md](./DOCS.md).

DayLog is one personal app for one user, built with Flutter for iOS first (the Linux desktop build is used
for development and tests). It is the merger of TimeLog and QuestLog, loads the data of the two old apps and,
since 1.1.0, adds the Energy module, the one feature neither app had.

## Navigation

- The module bar shows Timer, History and Statistics in **Time**, Quests and Missions in **Quests**, Calendar
  and Notes in **Office** (Kancelář), Record, Day and History in **Energy**, and one tab in **Settings**. The drawer groups the same pages in sections.
- Tap the module button to pick a module, or swipe across it to return to the previous module. The app
  remembers each module's last page during a session and restores the most recently shown page after restart.
- Settings → Experiments controls which side holds the module button, whether the side drawer is available,
  and the font weight of page and sheet titles.
- A link such as `daylog://timer` opens a page: `timer`, `history`, `statistics`, `quests`, `missions`,
  `calendar`, `notes`, `energy`, `energyDay`, `energyHistory` or `settings`. A Home Screen icon from the Shortcuts app can open any of them.

## Timer, History and Statistics

- Countdown timer with adjustable duration (5–60 minutes, 5-minute steps), an alarm sound and a native
  notification when it finishes, even while backgrounded; a running or paused timer is restored after a restart.
- iOS Live Activity and Dynamic Island with pause, resume and stop from the lock screen.
- Time entries are logged on completion or manual stop, with a description and one of twelve activity types
  (Work, Housework, Meeting, Communication, Travel, Entertainment, Exercise, Self-development, Rest, Hygiene,
  Meal, Other), most with subtypes shown as shades of the type's colour. Work and Housework take a project
  name, Other a free-text name, with suggestions kept apart for paid work, unpaid work, housework and others.
- History shows a daily summary and lets you add past entries. Tap a row to edit it or swipe left to reveal
  Edit and Delete. The day starts at 03:00. An added or edited entry has a day and a time for both its start and
  its end, so it can be moved to another day or run past midnight (an end time picked before the start lands on
  the next day).
- Entries never overlap: an added or edited entry whose time collides with another one is refused with a message
  naming that entry, and a timer session keeps only the time no entry covers yet (an entry added by hand while the
  timer ran shortens it or splits it in two).
- Statistics: a daily or weekly view with a timeline, the time by activity type (with subtypes), by project and by
  name, and the untracked time (16 waking hours a day minus the tracked time).
- Recurring reminders for habits with a time window, an interval and active days, which repeat until marked done
  and can be snoozed. Tap a reminder to edit it in a bottom sheet or swipe left to reveal Delete. (The daily "start the timer" reminder of TimeLog was removed; the app cancels one an older
  version left scheduled.)

## Quests, Missions and the Board

- **Quests** are one-off tasks with an effort tier (moment, hour, part of a day, full day; 10, 25, 50 or 100 XP).
  The Board has two sections, Today and Todo; quests are reordered and moved between sections by dragging.
- **Missions** are long-term goals made of quests, with a progress ring and a bonus XP reward (small, medium,
  large) when the last quest is done. They can be reordered by dragging; their quests reach the Board only when
  posted there from the quest's edit sheet.
- **Deadline**: a quest can have a date; it shows in the Calendar as an event, and an open quest past its date is
  marked Overdue.
- **XP and levels** are shown in the hero bar; completing a quest or mission opens a reward card, and reopening
  one takes the XP back.
- **Recurring missions** are posted automatically from rules set in Settings (daily, weekly, biweekly, monthly,
  quarterly or yearly). The Board day rolls over at 04:00.

## Calendar

- A month overview, a day sheet, event detail, an event form, search and a type filter. Eleven event types, each
  with its own colour, repeating daily, weekly, monthly or yearly. The first start fills it with the Czech public
  holidays, notable and folk days and name days.
- An event with "On the board" shows on the Board on its day and earns 10 to 100 XP when completed. The address
  field suggests addresses from earlier events and forgets those unused for 30 days. An event of several days is
  drawn as one bar across its days.

## Notes

- Folders and sub-Folders of any depth hold Notes, written in a WYSIWYG editor (Markdown underneath: headings,
  bold, italic, code, links, lists, checklists, quotes) that saves by itself. A Note has a title field; left empty,
  the name follows the first line.
- Rename, move and delete; deleting moves a node to the Trash for 30 days, where it can be read, restored or
  deleted for good.

## Energy

A personal experiment, not a health measurement: the values are your own rating.

- **Record** page: the last state (energy as a large figure with a meter, mood out of 5, focus, tags), the time of the
  next reminder, today's count and average, and the actions at the bottom: *New entry*, *Note* and *Going to sleep*.
- **Entries**: energy 0-100 and mood 1-5 are required, focus 0-100 is optional, then tags (22 fixed ones in five groups,
  chosen in one picker) and a note. The form starts at your last values, so *No change* saves an entry in one tap. The time
  chip changes the date and the time, so a forgotten entry can be added later; a time in the future is refused.
- **Morning**: the first entry of a day (the day starts at 04:00) also records the night: when you fell asleep (from
  *Going to sleep*), when you woke up, the computed length, a quality of 1-5 and the night wake-ups.
- **Going to sleep** saves the start of the night and silences reminders until the next morning entry; if you forget the
  morning entry the first reminder still comes at the start of the window.
- **Note**: a thought with optional tags and no ratings; it is shown on the chart and in the list, never in the averages.
- **Day** page: entries, average, highest and lowest energy and average mood, the sleep line, a chart with a point for each
  entry at its real time (no values between them), a mood strip, Calendar meetings as bands and notes as markers, and the
  list of the day. Tap a row to edit it, swipe it to the left to delete it (with undo).
- **History** page: a month calendar; a day with entries is a raised cell with a bar that grows with its average energy.
- **Reminders**: every 30, 45, 60, 90 or 120 minutes inside a window (08:00-21:00, one hour by default), not during timed
  Calendar events, not at night and not within 15 minutes after an entry. The notification offers *Beze změny* (saves an
  entry with your last values without opening the app) and *Zapsat*. It has its own sound, "Kapka".
- **Export**: Settings → Energy · data → Export to CSV shares one file of all entries; the regular DayLog export contains
  the Energy data too.

## Settings and data

- Edit the hero name from the profile card. Settings also includes language (Czech, English or the device's), light, dark or system appearance, recurring mission
  rules and the Home Screen shortcut guide (each on a page of its own), the recurring reminders and the testing
  tools, data export and import, and the licences of the bundled font with the version below them.
- One theme, the blue one, in a dark and a light variant; further themes are one more entry in a registry.
- **Export**: Settings → Data → Export data saves every table and the stored preferences into one JSON file and
  opens the share sheet.
- **Import**: Settings → Data → Import data loads an export file of QuestLog, TimeLog or DayLog, shows what it
  replaces and asks first. It runs in one transaction and compares the row counts before it commits.
- **Local only**: the data lives in one SQLite file on the device through Drift. There is no server, no account and
  no network access.

## Not in the app

Streaks, a Today page, XP for tracked time, a mini timer bar, an assistant or a journal. The Tasks tab of TimeLog was
already unreachable in TimeLog 1.2.0; neither its screen nor its data is carried over (an import skips them).
