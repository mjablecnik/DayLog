# Design Document: Energy Module

## Overview

The Energy_Module is a new feature folder `lib/energy/` built like the Calendar: Drift tables in `data/`, pure rules in
`domain/`, an `EnergyService` and the Reminder_Scheduler in `services/`, Riverpod providers, and the three Module_Pages
with their sheets in `ui/`. The Shell registers the Module and its Destinations, routes Energy_Reminder taps and
injects the Energy settings groups into the Settings_Page; nothing outside the Shell and `lib/startup.dart` imports
`lib/energy/`.

**Key design decisions:**
- **One `energy_entries` table for all three kinds** with a `kind` column and check constraints, plus
  `energy_entry_tags`, `energy_sleeps` and a singleton `energy_settings` row. Everything lives in the DayLog
  database, so the schema-agnostic Backup_Export picks it up without changes (Requirement 17.3).
- **The Morning_Entry is derived, then stored**: the Entry_Sheet vs. Morning_Sheet choice uses the pure rule "the
  Energy_Day has no Entry with values yet"; the saved Morning_Entry carries `kind = morning` and a `sleep_id`, so later
  edits of times never silently change which Entry is the morning one.
- **Pure, clock-driven scheduling**: `computeReminderSlots` is a pure function of Energy_Settings, now, the Open_Sleep,
  the newest Entry and the Meetings; the scheduler only diff-applies its result. It is the target of property tests.
- **Notifications share the existing plugin**: `ReminderService` (Time module) owns the single
  `FlutterLocalNotificationsPlugin`. It gets three injected hooks from `lib/startup.dart` — extra Darwin categories,
  a handler for non-Time responses and the background entry point — so `lib/time_tracking/` still imports no feature.
- **Background Unchanged_Action** writes to the database from the background isolate through a small
  `EnergyBackgroundWriter` that opens its own `AppDatabase` connection to the same file. This is the only path that
  saves without the App's UI; it is verified on the iPhone by Martin (the sandbox cannot run iOS).
- **Drawn, not charted**: the Energy_Chart is a `CustomPainter`; no chart package is added.

```mermaid
graph LR
  Shell[Shell / startup.dart] --> UI[energy/ui]
  Shell --> Router[EnergyNotificationRouter]
  UI --> Providers[energy/services/energy_providers.dart]
  Providers --> Service[EnergyService]
  Providers --> Scheduler[EnergyReminderScheduler]
  Service --> DB[(AppDatabase: energy_* tables)]
  Scheduler --> Slots[domain/reminder_slots.dart]
  Scheduler --> Cal[calendar/services CalendarService.occurrencesIn]
  Scheduler --> Plugin[ReminderService.plugin]
  Router --> Service
  BG[EnergyBackgroundWriter] --> DB
```

## Architecture

### Saving an entry from a reminder action

```mermaid
sequenceDiagram
  participant N as iOS notification
  participant P as ReminderService plugin
  participant R as EnergyNotificationRouter
  participant S as EnergyService
  participant Sch as EnergyReminderScheduler
  N->>P: action "unchanged" (app running)
  P->>R: onOtherResponse(response)
  R->>S: saveUnchanged(at: clock.now())
  S-->>Sch: entries changed
  Sch->>P: reschedule
  Note over N,P: app suspended or killed
  N->>P: action "unchanged" in background isolate
  P->>R: energyNotificationBackgroundHandler(response)
  R->>S: EnergyBackgroundWriter.saveUnchanged()
```

A tap or the „Zapsat“ action sets `pendingEnergyOpenProvider` (and a SharedPreferences key for a cold start, as
`TimeTrackingBootstrap` does for Recurring_Reminders); the Shell listens, shows the Record_Page and opens the
Morning_Sheet or Entry_Sheet.

### Rescheduling triggers

`EnergyReminderScheduler.reschedule()` runs on: startup (after settings load), `AppLifecycleState.resumed`, any change
of the `energy_entries`, `energy_sleeps` or `energy_settings` streams, any change of `CalendarService.watchRange` over
the next 48 hours, and after a Backup_Export import (`refreshAfterImport` in `lib/startup.dart`). Calls are debounced
by 500 ms. iOS keeps scheduled local notifications across a device restart, so a restart needs no extra handling;
the next App start reschedules anyway. On resume the local time zone is re-read (`FlutterTimezone`) before computing (Requirement 10.8, 10.9).

## Project Structure

```
lib/energy/
├── data/
│   ├── energy_tables.dart          # Drift tables EnergyEntries, EnergyEntryTags, EnergySleeps, EnergySettingsTable
│   ├── energy_models.dart          # EnergyEntry, EntryKind, SleepRecord, EnergySettings, EntryDraft (immutable)
│   └── energy_mappers.dart         # row <-> model
├── domain/
│   ├── energy_day.dart             # energyDayOf, isMorningDue, lastValues
│   ├── day_summary.dart            # DaySummary.of(entries)
│   ├── sleep_math.dart             # sleepLength, validateSleep
│   ├── reminder_slots.dart         # computeReminderSlots (pure)
│   ├── tag_catalog.dart            # EnergyTag, TagGroup, tagCatalog
│   └── energy_csv.dart             # buildEnergyCsv (pure)
├── services/
│   ├── energy_service.dart         # CRUD, Open_Sleep, saveUnchanged, watch streams
│   ├── energy_reminder_scheduler.dart
│   ├── energy_notifications.dart   # ids, payloads, categories, router, background handler/writer
│   └── energy_providers.dart       # Riverpod providers
└── ui/
    ├── screens/
    │   ├── record_screen.dart      # Record_Page incl. night card
    │   ├── day_screen.dart         # Day_Page
    │   └── energy_history_screen.dart
    ├── sheets/
    │   ├── entry_sheet.dart        # Entry_Sheet (new + edit)
    │   ├── morning_sheet.dart      # Morning_Sheet (new + edit)
    │   ├── note_sheet.dart         # Note_Sheet (new + edit)
    │   ├── tag_picker_sheet.dart   # Tag_Picker
    │   └── sleep_dialog.dart       # Sleep_Dialog
    ├── widgets/
    │   ├── last_state_card.dart
    │   ├── energy_chart.dart       # CustomPainter + hit testing
    │   ├── day_summary_tiles.dart
    │   ├── entry_list.dart         # rows, swipe delete
    │   ├── tag_row.dart
    │   ├── time_chip.dart
    │   └── energy_month_grid.dart
    └── energy_settings_groups.dart # the two Settings groups
lib/ui_kit/controls/
├── value_slider.dart               # Value_Slider (new)
└── scale_picker.dart               # Scale_Picker (new)
assets/icons/bolt.svg, assets/icons/tag.svg
ios/Runner/energy_reminder.wav     # Energy_Sound (Xcode resource)
assets/sounds/energy_reminder.wav  # same file for the settings preview (audioplayers)
```

No directory exceeds 8 source files.

## Components and Interfaces

### 1. Tables (`lib/energy/data/energy_tables.dart`)

```dart
class EnergyEntries extends Table {           // energy_entries
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();            // 'check' | 'morning' | 'note'
  DateTimeColumn get recordedAt => dateTime()();
  IntColumn get utcOffsetMinutes => integer()();
  IntColumn get energy => integer().nullable()();   // 0..100, null only for note
  IntColumn get mood => integer().nullable()();     // 1..5, null only for note
  IntColumn get focus => integer().nullable()();    // 0..100
  TextColumn get note => text().nullable()();
  IntColumn get sleepId => integer().nullable().references(EnergySleeps, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
class EnergyEntryTags extends Table {         // energy_entry_tags, PK (entry_id, tag_key)
  IntColumn get entryId => integer().references(EnergyEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagKey => text()();
}
class EnergySleeps extends Table {            // energy_sleeps
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get sleepStart => dateTime().nullable()();
  DateTimeColumn get wakeTime => dateTime().nullable()();   // null = Open_Sleep
  IntColumn get quality => integer().nullable()();          // 1..5
  IntColumn get nightWakeups => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
class EnergySettingsTable extends Table {     // energy_settings, single row id = 1
  IntColumn get id => integer()();
  BoolColumn get remindersEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get windowStartMinutes => integer().withDefault(const Constant(480))();
  IntColumn get windowEndMinutes => integer().withDefault(const Constant(1260))();
  IntColumn get intervalMinutes => integer().withDefault(const Constant(60))();
  BoolColumn get respectMeetings => boolean().withDefault(const Constant(true))();
}
```

Check constraints (via `customConstraints` / `check`): `kind IN ('check','morning','note')`; `energy BETWEEN 0 AND
100`; `mood BETWEEN 1 AND 5`; `focus BETWEEN 0 AND 100`; for `kind <> 'note'` energy and mood not null; for
`kind = 'note'` note not blank; `interval_minutes IN (30,45,60,90,120)`; `window_end_minutes > window_start_minutes`;
`night_wakeups >= 0`; `quality BETWEEN 1 AND 5`. Indexes: `energy_entries(recorded_at)`.

### 2. Database (`lib/database/app_database.dart`)

Add the four tables, `schemaVersion => 2`, an `onUpgrade` step `from < 2` that creates them and inserts the settings
row, and insert the settings row in `onCreate`. Dump `drift_schemas/drift_schema_v2.json` and add a migration test.

### 3. Models (`lib/energy/data/energy_models.dart`)

```dart
enum EntryKind { check, morning, note }

class EnergyEntry {
  final int id; final EntryKind kind; final DateTime recordedAt; final int utcOffsetMinutes;
  final int? energy; final int? mood; final int? focus; final String? note;
  final Set<String> tagKeys; final SleepRecord? sleep;
  final DateTime createdAt; final DateTime updatedAt;
  bool get hasValues => kind != EntryKind.note;
}
class SleepRecord { final int id; final DateTime? sleepStart; final DateTime? wakeTime;
  final int? quality; final int nightWakeups; bool get isOpen => wakeTime == null && sleepStart != null; }
class EnergySettings { final bool remindersEnabled; final int windowStartMinutes; final int windowEndMinutes;
  final int intervalMinutes; final bool respectMeetings; static const defaults = EnergySettings(...); }
class EntryDraft { final EntryKind kind; final DateTime recordedAt; final int? energy; final int? mood;
  final int? focus; final String? note; final Set<String> tagKeys; final SleepDraft? sleep; }
class SleepDraft { final DateTime? sleepStart; final DateTime wakeTime; final int quality; final int nightWakeups; }
typedef LastValues = ({int energy, int mood, int? focus, DateTime at});
```

### 4. Domain (`lib/energy/domain/`)

```dart
// energy_day.dart
DateTime energyDayOf(DateTime recordedAt);                    // = todayOf(recordedAt) from core/board_day.dart
bool isMorningDue(List<EnergyEntry> entriesOfDay);            // no entry with values
LastValues? lastValues(List<EnergyEntry> entries, DateTime before);

// day_summary.dart
class DaySummary { final int count; final int avgEnergy; final int maxEnergy; final int minEnergy;
  final double avgMood; static DaySummary? of(List<EnergyEntry> entriesOfDay); } // null when no values

// sleep_math.dart
Duration? sleepLength(DateTime? sleepStart, DateTime wakeTime);   // null when start unknown
SleepError? validateSleep(DateTime? sleepStart, DateTime wakeTime); // startNotBeforeWake

// reminder_slots.dart
class ReminderSlot { final DateTime at; final bool morning; }
typedef Interval = ({DateTime start, DateTime end});
List<ReminderSlot> computeReminderSlots({
  required EnergySettings settings, required DateTime now, required DateTime? openSleepStart,
  required DateTime? newestValueEntryAt, required Set<DateTime> energyDaysWithValues,
  required List<Interval> meetings, int limit = 13, Duration horizon = const Duration(hours: 48),
});

// tag_catalog.dart
class EnergyTag { final String key; final String emoji; final String Function(AppLocalizations) label; }
class TagGroup { final String key; final String Function(AppLocalizations) label; final List<EnergyTag> tags; }
const List<TagGroup> tagCatalog; // 5 groups, 23 tags, keys e.g. 'coffee','tea','energy_drink','meal','snack',
// 'sweets','water','alcohol','fitness','sport','dance','walk','nap','pain','rest','deep_work','thinking','meeting',
// 'friends','stress','tv','pc_games','phone'

// energy_csv.dart
String buildEnergyCsv(List<EnergyEntry> entries); // header + rows, RFC 4180, '\r\n' line ends
```

`computeReminderSlots` contract: candidate times are `windowStart + k·interval ≤ windowEnd` on each local date in
`[now, now + horizon]`, built with the `DateTime(y, m, d, h, min)` constructor (wall clock, DST-safe); keep those
`> now`; drop all if `!remindersEnabled`; while `openSleepStart != null` drop those before the first Reminder_Window
start after `openSleepStart` (Requirements 6.6, 6.7); drop those within 15 minutes after `newestValueEntryAt`; when
`respectMeetings`, drop those in any `[start, end)` meeting; mark `morning` when the slot's Energy_Day is not in
`energyDaysWithValues`; return the earliest `limit`, sorted.

### 5. EnergyService (`lib/energy/services/energy_service.dart`)

```dart
class EnergyService {
  EnergyService(AppDatabase db, Clock clock);
  Stream<List<EnergyEntry>> watchDay(DateTime energyDay);
  Stream<List<EnergyEntry>> watchRange(DateTime fromDay, DateTime toDay); // history month
  Stream<EnergyEntry?> watchNewestWithValues();
  Stream<SleepRecord?> watchOpenSleep();
  Stream<EnergySettings> watchSettings();
  Future<EnergyEntry> create(EntryDraft draft);          // validates, morning completes Open_Sleep
  Future<EnergyEntry> update(int id, EntryDraft draft);
  Future<DeletedEntry> delete(int id);                  // snapshot for undo
  Future<void> restore(DeletedEntry snapshot);
  Future<EnergyEntry?> saveUnchanged({String? note, Set<String> tagKeys = const {}}); // null without LastValues
  Future<SleepRecord> goToSleep(DateTime sleepStart);   // creates or moves the Open_Sleep
  Future<void> cancelSleep();
  Future<void> updateSettings(EnergySettings settings);
  Future<List<EnergyEntry>> allEntries();               // for CSV_Export
}
```

All writes run in `db.runTransaction`. Validation throws `DomainError` subclasses: `FutureTimeError`,
`SleepOrderError`, `MissingValueError`, `BlankNoteError`, `InvalidWindowError`, `MorningExistsError` (a second
Morning_Entry for one Energy_Day).

### 6. Notifications (`lib/energy/services/energy_notifications.dart`)

```dart
const String energyPayloadPrefix = 'energy:';         // 'energy:open' | 'energy:morning'
const String energyCategoryId = 'energy_reminder';      // actions: unchanged, open
const String energyMorningCategoryId = 'energy_morning'; // action: open
const String energyActionUnchanged = 'energy_unchanged';
const String energyActionOpen = 'energy_open';
const int energyNotificationIdBase = 2000000000;      // base..base+12; Time uses 1001 and 2000+reminderId*100+slot
List<DarwinNotificationCategory> energyCategories(AppLocalizations l);
class EnergyNotificationRouter { Future<void> handle(NotificationResponse response); }
@pragma('vm:entry-point') void energyNotificationBackgroundHandler(NotificationResponse response);
class EnergyBackgroundWriter { static Future<void> saveUnchanged(DateTime at); } // own AppDatabase, closes after
```

`energyActionUnchanged` uses `DarwinNotificationActionOption` none (background), `energyActionOpen` uses
`foreground`. The category set is built in Czech or English from the App language at startup.

Changes in `lib/time_tracking/services/reminder_service.dart` (no feature import): `initialize` gains
`List<DarwinNotificationCategory> extraCategories`, `void Function(NotificationResponse)? onOtherResponse` and
`DidReceiveBackgroundNotificationResponseCallback? backgroundHandler`; a response whose payload is not a
Recurring_Reminder payload goes to `onOtherResponse`. A top-level `appNotificationBackgroundHandler` in
`lib/startup.dart` dispatches to `recurringReminderBackgroundHandler` or `energyNotificationBackgroundHandler` by
payload prefix.

### 7. EnergyReminderScheduler (`lib/energy/services/energy_reminder_scheduler.dart`)

```dart
class EnergyReminderScheduler {
  EnergyReminderScheduler(FlutterLocalNotificationsPlugin plugin, EnergyService energy,
      CalendarService calendar, Clock clock, LocalizationsLoader loadL10n);
  Future<void> reschedule();          // compute slots, cancel the ids base..base+12, schedule new ones
  Future<DateTime?> nextReminder();   // first slot, for the Record_Page
}
```

Each slot is scheduled with `zonedSchedule` (`AndroidScheduleMode.inexactAllowWhileIdle`, `tz.local`), the
`energy_reminder.wav` sound on Darwin, `threadIdentifier: 'energy'` and the category by `slot.morning`. Before each
schedule the delivered Energy_Reminders are removed when the App is in the foreground; on iOS identical
`threadIdentifier` plus the fixed id range keeps at most one shown (Requirement 10.10). Meetings come from
`calendar.occurrencesIn(today, today + 2 days)` mapped to intervals for events with `startMinute != null`.

The plugin instance and the localizations loader reach the scheduler through two providers declared in
`energy_providers.dart` (`energyNotificationPluginProvider`, `energyL10nLoaderProvider`) that throw until
`lib/startup.dart` overrides them with `ReminderService.plugin` and the App's loader, so `lib/energy/` never imports
`lib/time_tracking/`.

### 8. Providers (`lib/energy/services/energy_providers.dart`)

`energyServiceProvider`, `energySchedulerProvider`, `energySettingsProvider` (stream), `energyDayProvider(day)`,
`energyMonthProvider(month)`, `newestEntryProvider`, `openSleepProvider`, `nextReminderProvider`,
`pendingEnergyOpenProvider` (`StateProvider<EnergyOpen?>` with `EnergyOpen { entry, morning }`), and
`selectedEnergyDayProvider` shared by the Energy_History_Page and the Day_Page.

### 9. UI

- **Record_Page** (`ui/screens/record_screen.dart`): `LastStateCard`, a Grouped_List (next reminder, today row), a
  spacer, then the bottom action column (two secondary buttons, primary button). Night variant while
  `openSleepProvider` has a value. Matches renders `02-home`, `10-night`.
- **Entry_Sheet / Morning_Sheet / Note_Sheet** (`ui/sheets/`): App_Sheets with a pinned header, the controls, a
  flexible spacer, the Tag_Row (not in the Morning_Sheet), the multiline field (`AppTextField` with `minLines: 2`,
  `maxLines: 6`) and the bottom buttons. Edit mode adds the date Time_Chip and „Smazat“. Renders `04`, `05`, `07`,
  `08`, `14`.
- **Time_Chip** (`widgets/time_chip.dart`): shows `HH:MM` (and the date when it is not today); a tap opens a date
  and time picker (`showDatePicker` limited to the past, then `showTimePicker`).
- **Tag_Picker** (`tag_picker_sheet.dart`): returns `Set<String>`; groups as captions with wrap of chips. Render `06`.
- **Sleep_Dialog** (`sleep_dialog.dart`): confirm dialog with a time field. Render `09`.
- **Day_Page** (`day_screen.dart`): header with day navigation and a „+“ Header_Action (Entry_Sheet on the shown
  day: now for today, 12:00 for a past day), `DaySummaryTiles`, sleep line, `EnergyChart`, hint,
  `EntryList`; empty state. Renders `11`, `12`, `13`.
- **EnergyChart** (`widgets/energy_chart.dart`): `CustomPainter` with layout constants from the theme tokens; returns
  hit regions for points and markers; tap shows a small popover. Semantics: one label per point
  („14:45, energie 45 %, nálada 3“).
- **Energy_History_Page** (`energy_history_screen.dart`, `widgets/energy_month_grid.dart`): render `15`.
- **Settings groups** (`ui/energy_settings_groups.dart`): `EnergySettingsGroups` widget passed by the Shell in
  `moduleGroups` next to `TimeSettingsGroups`. Render `16`.
- **Value_Slider** (`lib/ui_kit/controls/value_slider.dart`):
  `ValueSlider({required int? value, required ValueChanged<int?> onChanged, int? ghost, required String minLabel, required String maxLabel, String? hint, required String label, bool optional = false})`
  — 26 px thumb, 8 px track, step 1 by drag and 5 by semantics; when `optional` and `value == null` it draws an
  empty track with „nevyplněno“, a touch sets the value, and a small clear button sets it back to null.
- **Scale_Picker** (`lib/ui_kit/controls/scale_picker.dart`):
  `ScalePicker({required int? value, required ValueChanged<int> onChanged, required String minLabel, required String maxLabel, ScaleTone tone = ScaleTone.accent})`
  — five 44 px buttons; `ScaleTone.mood` uses the warm mood colour.

New palette role: `mood` (light `#B0632A`, dark `#E59A62`) in `lib/theme/tokens.dart` and every `ThemeDefinition`;
the meeting band reuses the Calendar's meeting event colour.

### 10. Shell (`lib/shell/`)

- `destination.dart`: add `energy`, `energyDay`, `energyHistory` (link names `energy`, `energyDay`,
  `energyHistory`), icons `bolt`, `statistics`, `calendar`, labels `energy_tabRecord`, `energy_tabDay`,
  `energy_tabHistory`.
- `module.dart`: `energy([Destination.energy, Destination.energyDay, Destination.energyHistory])`, launchable
  `[time, quests, office, energy]`, icon `IconAsset.bolt`, label `energy_moduleName`.
- `app_drawer.dart`: section `energy_drawerSection` with `[Module.energy]` after the Kancelář section.
- `app_shell.dart`: pages for the three Destinations; `EnergySettingsGroups` in `moduleGroups`; listens to
  `pendingEnergyOpenProvider` to show the Record_Page and open the right sheet.

### 11. Startup (`lib/startup.dart`)

Wire `ReminderService.initialize(extraCategories: energyCategories(l10n), onOtherResponse: router.handle,
backgroundHandler: appNotificationBackgroundHandler)`, start `EnergyReminderScheduler` after settings are ready,
subscribe the rescheduling triggers and call `reschedule()` from `refreshAfterImport`.

### 12. CSV export (`lib/energy/domain/energy_csv.dart`, settings row)

The row writes `buildEnergyCsv(await service.allEntries())` to a temp file and shares it with `share_plus`
(`SharePlus.instance.share(ShareParams(files: [XFile(path)]))`), as `lib/database/export/export_service.dart` does.

## Data Models

| Table | Key columns | Notes |
|---|---|---|
| `energy_entries` | id, kind, recorded_at, utc_offset_minutes, energy, mood, focus, note, sleep_id, created_at, updated_at | index on recorded_at |
| `energy_entry_tags` | (entry_id, tag_key) PK | cascade on entry delete |
| `energy_sleeps` | id, sleep_start, wake_time, quality, night_wakeups, created_at, updated_at | open = wake_time null and sleep_start not null; at most one open (service rule) |
| `energy_settings` | id = 1, reminders_enabled, window_start_minutes, window_end_minutes, interval_minutes, respect_meetings | defaults 1, 480, 1260, 60, 1 |

Deleting a Morning_Entry deletes its Sleep in the service (the FK only nulls `sleep_id`).

CSV columns (Requirement 16.2): `recorded_at` `2026-12-11T14:45:00+01:00`; `energy_day` `2026-12-11`; `kind`;
`energy`; `mood`; `focus`; `note`; `tags` `meeting;coffee`; `sleep_start`, `wake_time` ISO 8601 with offset;
`sleep_minutes` integer; `sleep_quality`; `night_wakeups`; `created_at`, `updated_at` ISO 8601 with offset.

Sleep state machine: `none → open (goToSleep) → complete (morning entry)`; `open → none (cancelSleep)`;
`none → complete` (morning entry without „Jdu spát“, sleep_start possibly null).

## Correctness Properties

### Property 1: Slots stay inside the window

*For any* Energy_Settings, now and inputs, every slot returned by `computeReminderSlots` SHALL lie after now, on the
interval grid of its local date, and at or between the Reminder_Window start and end.

**Validates: Requirements 10.1, 10.3, 10.9**

### Property 2: No slot during a meeting, after an entry, while asleep or when disabled

*For any* inputs, no returned slot SHALL fall in `[start, end)` of a Meeting when Respect_Meetings is on, within 15
minutes after the newest Entry with values, or before the first Reminder_Window start after the Sleep_Start of an Open_Sleep, and the
result SHALL be empty when Reminders_Enabled is off.

**Validates: Requirements 6.6, 6.7, 10.2, 10.4, 10.6**

### Property 3: Bounded and ordered

*For any* inputs, `computeReminderSlots` SHALL return at most 13 slots, strictly increasing, and they SHALL be the
earliest of all slots that pass the filters.

**Validates: Requirements 10.7**

### Property 4: Morning flag

*For any* inputs, a slot SHALL be marked morning exactly when its Energy_Day has no Entry with values.

**Validates: Requirements 11.2, 11.3**

### Property 5: Day summary uses only valued entries

*For any* list of Entries of one Energy_Day, `DaySummary.of` SHALL be null when no Entry has values, and otherwise
its count, average, minimum and maximum Energy and average Mood SHALL equal those of the Check_Entries and
Morning_Entries alone.

**Validates: Requirements 7.4, 13.4, 13.5, 13.14**

### Property 6: CSV round trip

*For any* list of Entries (including Note_Text with commas, quotes and line breaks), parsing `buildEnergyCsv` with an
RFC 4180 parser SHALL yield one row per Entry in time order with the original values.

**Validates: Requirements 16.2, 16.3, 16.4**

### Property 7: Last values

*For any* list of Entries and time t, `lastValues` SHALL return the values of the newest Entry with values whose
Recorded_Time is at or before t, ignoring Note_Entries.

**Validates: Requirements 4.3, 4.8, 7.4, 11.4**

## Error Handling

| Category | Trigger | Behaviour |
|---|---|---|
| `FutureTimeError` | Recorded_Time later than now | Form stays open, error text „Čas nemůže být v budoucnu“ |
| `SleepOrderError` | Sleep_Start not before Wake_Time | Form stays open, „Usnutí musí být před probuzením“ |
| `MorningExistsError` | Second Morning_Entry for one Energy_Day | Form stays open, „Ranní záznam pro tento den už existuje“ |
| `BlankNoteError` | Note_Entry with blank text | Save button disabled; service also rejects |
| `InvalidWindowError` | Window end ≤ start | Picker stays open, „Konec musí být po začátku“ |
| `StorageError` | SQLite failure | Existing app-wide error snackbar; nothing partially saved (transaction) |
| Permission denied | Notifications not allowed | Reminders switch stays on, hint „Notifikace nejsou povolené v nastavení iPhonu“ under it and on the Record_Page |
| Background write failure | Unchanged_Action in background fails | Nothing saved, no crash; logged without personal data |
| No Last_Values | Unchanged_Action or „Beze změny“ with no history | Button disabled; the morning category has no unchanged action |

## Testing Strategy

- **Unit and property tests** (`flutter_test` + `glados`, under `test/energy/domain/`): Properties 1–7,
  `sleepLength`, `isMorningDue`, `energyDayOf` around 04:00 and DST dates, `tagCatalog` has 22 unique keys.
  Tag property tests `Feature: energy-module, Property N: …`.
- **Service tests** (`test/energy/services/`) on `AppDatabase.forTesting(NativeDatabase.memory())` with a fake Clock:
  create/update/delete/restore, morning completes the Open_Sleep, goToSleep twice moves the start, saveUnchanged,
  constraint violations, settings defaults; scheduler with a fake plugin records scheduled ids, sounds, categories.
- **Migration test** (`test/database/`): open a v1 database, migrate to v2, existing rows kept, energy tables empty,
  settings row present; Backup_Export round trip with energy rows; import of a v1 export leaves energy empty.
- **Widget tests** (`test/energy/ui/`): Record_Page states (empty, normal, night), Entry_Sheet prefill and tick,
  „Beze změny“ disabled without history, Morning_Sheet fits 390 × 844 without scroll, Tag_Row chips and „+N“,
  Tag_Picker toggling, Day_Page empty state, day navigation across a month boundary, history month switch,
  settings validation; Value_Slider and Scale_Picker semantics in `test/ui_kit/`.
- **Goldens** (`test/goldens/`): Record_Page, Entry_Sheet, Morning_Sheet, Tag_Picker, Day_Page, history, settings in
  light and dark, compared by eye with `.design/energy-preview/renders/`.
- **Architecture test**: add `energy` to the feature folders in `test/architecture/feature_imports_test.dart`:
  `energy/` may import shared folders, `database/` and `calendar/services` + `calendar/data`; only `shell/`,
  `database/` (tables) and `lib/startup.dart` may import `energy/`.
- **Manual on iPhone** (Martin): notification sound, actions with the App killed, morning variant, meeting skip,
  DST/time-zone change, share sheet for CSV.
