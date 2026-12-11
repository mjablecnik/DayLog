# DayLog Energy module: design reference

The visual reference and the agreed decisions for the new **Energy** module ("Energie") of DayLog 1.1.0. Agreed
with Martin on 2026-12-11. It starts from `ENERGY_MAP_brief.pdf` (the original Czech brief, here for reference);
where this README differs from the brief, this README wins. The spec written from it wins over both.

## What is here

```
.design/energy-preview/
├── README.md              this file: decisions, then the render index
├── ENERGY_MAP_brief.pdf   the original product brief (Czech)
├── index.html             review page: flow, 16 mockups (light/dark toggle), decision table (Czech)
├── render.mjs             regenerates renders/ from index.html
└── renders/               PNG of every mockup, dark/ and light/, 2.7x: the check during development
```

Regenerate after editing `index.html` (Chromium is pre-installed, never run `playwright install`):

```bash
NODE_PATH=../WorkLog/node_modules node .design/energy-preview/render.mjs
```

The mockups reuse the tokens of `.design/redesign-preview/` (specs 004-006); the module bar is variant 2. Where a
mockup and a spec requirement differ, the requirement wins.

## Decisions

### Scope and placement
- A new module `Module.energy` (the fourth launcher tile after the Office module of spec 008, its own Drawer section „Energie“) with three pages: **Záznam** (record, home), **Den** (day overview), **Historie**
  (month calendar). A fifth tile in the module launcher, deep link `daylog://energy`.
- Version `1.1.0-dev.0` via `scripts/release.sh`. This is the first feature that neither TimeLog nor QuestLog had:
  the "pure move" rule in `CLAUDE.md` gets an exception for this module.
- Data in the existing Drift database (new tables + migration + schema dump), included in the DayLog backup
  export/import, plus a separate CSV export of all entries and notes.
- Out of scope: weekly/monthly charts, AI, Apple Health / watches, the iPhone system calendar, editing the tag list
  in the app, multi-user anything. The values are the user's own rating, never presented as a health measurement.

### Entries
- **Entry**: `recorded_at` (local date-time with offset), energy 0-100 (required), mood 1-5 (required), focus
  0-100 (optional), note (optional), tags (optional), `created_at`, `updated_at`. Every save is a new entry.
- **Morning entry**: the first entry of a day; the day starts at 04:00 like the Board_Day (also opened by
  "Vstávám"). The whole form fits on **one screen without scrolling**. On top a sleep card: sleep start (from
  "Jdu spát", editable; asked for when missing) → wake time (prefilled with now, editable) as two time chips, the
  computed sleep length (never typed), sleep quality 1-5 and "Vzbudil ses v noci" (stepper, default 0). Below it
  the same values as the daytime entry: energy, mood, focus (a slider like during the day). The note field
  "Jak se dnes cítíš?" is at the bottom right above "Uložit ráno". No tags.
- **Daytime entry**: energy, mood, focus prefilled with the **last recorded values** (a tick on the slider shows
  the last value), then tags; the "Co se změnilo?" text field sits at the bottom, right above the buttons, within
  thumb reach (the same in the edit sheet). The keyboard does not open by itself. Every note field (daytime,
  morning, standalone note, edit) is **multiline**: at least two lines tall, grows with the text up to about six
  lines, then scrolls inside; Enter makes a new line, saving is only by the button. "Beze změny" saves a new entry with the last
  values and the current time in one tap. (The brief forbade prefilling; Martin chose prefill.)
- **Standalone note**: any time, text + optional tags, no numbers. Shown as a marker on the chart's time axis and
  in the day list; never counted in averages.
- **"Jdu spát"**: a confirm dialog with the time (editable) stores the sleep start and silences reminders until the
  next morning entry. "Zrušit spánek" undoes it. The first reminder after the night comes at the start of the active window
  (08:00 by default), in the morning variant, also when the morning entry is not done yet (spec 009, Requirements
  6.6, 6.7).
- Every form shows the time as a chip; tapping it changes the time (and date when editing).
- Scale labels are always visible: energy "0 · úplně bez energie" / "100 · plná energie"; mood "1 · mizerná" /
  "5 · skvělá"; focus "0 · nesoustředím se" / "100 · plně soustředěný"; sleep quality "1 · mizerně" / "5 · výborně".

### Tags (22, fixed list)
| Group | Tags |
|---|---|
| 🍽 Jídlo a pití | ☕ Káva, 🍵 Čaj, 🥤 Energetický nápoj, 🍽 Jídlo, 🥪 Svačina, 🍰 Sladké, 💧 Voda, 🍺 Alkohol |
| 🏃 Pohyb | 🏋️ Fitness, 🏃 Sport, 💃 Tanec, 🚶 Procházka / venku |
| 🧍 Tělo | 😴 Šlofík, 🤕 Bolest / nemoc, 🧘 Odpočinek |
| 💼 Práce a lidi | 💻 Soustředěná práce, 👥 Schůzka, 🫂 Setkání s přáteli, 😤 Stres |
| 🎮 Volno | 📺 TV, 🎮 Hry na PC, 📱 Mobil / sociální sítě |

Multi-select. Kept compact so the form stays clean: every form (daytime entry, standalone note, edit) has a single
"Štítky" row (tag icon, "nepovinné", chevron). Selected tags show inside that row as chips (at most two, then
"+N"). Tapping the row opens the tag picker sheet over the form: all 22 tags under the five group captions on one
screen, no collapsing, no scrolling, no separate "recent" section; "Hotovo · N" returns to the form. The daytime
form then fits on one screen without scrolling. Tags are stored by a stable key, not by label.

### Reminders
- Interval (30 min, 45 min, 1 h default, 1.5 h, 2 h) inside an active window (default 08:00-21:00); can be off.
  No reminders at night, none between "Jdu spát" and the morning entry.
- A reminder slot that falls inside a **timed** event of the DayLog Calendar is skipped (all-day events are
  ignored); the next regular slot fires. Setting "Nerušit při schůzkách", default on.
- iOS cannot run code at fire time: the slots are computed ahead (iOS keeps at most 64 pending notifications) and
  rescheduled on app start, on any calendar change, on settings change and after each entry. Time-zone and DST
  changes are handled by computing slots in local time on reschedule.
- An own notification sound, different from the other DayLog notifications (bundled `.caf`, under 30 s).
- Text: "Jak se teď cítíš?" / "Naposledy 45 % ve 14:45. Co se změnilo?". Actions: **Beze změny** (saves without
  opening the app) and **Zapsat** (opens the entry form). An unanswered reminder is replaced, never stacked.
- Not checkable in the sandbox: real notifications, actions, sound (Martin checks on the iPhone).

### Day overview and history
- Summary: number of entries, average / max / min energy, average mood; the sleep line from the morning entry.
  An empty day shows an empty state, never zero averages; few entries get a "nemusí vystihnout celý den" hint.
- Chart: energy points at their real times (no interpolated values; a faint dotted line only links the order),
  morning point hollow, mood as small bars in a strip below, timed calendar events as shaded bands, notes as
  markers. Below: the chronological list; tap edits, swipe left deletes (with confirmation).
- History: month calendar; days with entries are raised cards with a bar whose length/opacity follows the average
  energy; today outlined; tapping a day opens it in **Den**. Month and year switching works across boundaries.

## Render index

| Render | Screen |
|---|---|
| `01-launcher` | Module launcher with the Energy tile |
| `02-home` | Záznam page: last state and next reminder on top; actions at the bottom within thumb reach ("Nový záznam" right above the module bar, "Poznámka" and "Jdu spát" right above it) |
| `03-notif` | Reminder on the lock screen with its actions |
| `04-entry` | Daytime entry, prefilled sliders, empty tag row, note field at the bottom |
| `05-entryfilled` | Daytime entry with selected tags in the row and a multiline note |
| `06-tagpick` | Tag picker sheet, all groups on one screen |
| `07-note` | Standalone note with the keyboard |
| `08-morning` | Morning entry, one screen |
| `09-sleepdlg` | "Jdu spát" confirmation |
| `10-night` | Záznam page while asleep |
| `11-day`, `12-daylist` | Day overview: charts and summary, entry list |
| `13-empty` | Day without entries |
| `14-edit` | Edit entry with delete |
| `15-history` | History month calendar |
| `16-settings` | Energy group in Settings |
