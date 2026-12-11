# Implementation Plan: Energy Module

## Overview

Build the Energy_Module in the new feature folder `lib/energy/` (data, domain, services, ui), two controls in
`lib/ui_kit/controls/`, the Energy tables with a v1 → v2 migration in `lib/database/`, the Shell and startup wiring,
and small injection hooks in `lib/time_tracking/services/reminder_service.dart`. Pure rules are covered by unit and
`glados` property tests, the service by in-memory database tests, the UI by widget tests and light/dark goldens
compared with `.design/energy-preview/renders/`. Spec `008-office-module` must be implemented first. Release as
`1.1.0-dev.0`.

## Tasks

- [x] 1. Foundation: data and domain
  - [x] 1.1 Tables and migration
    - Create `lib/energy/data/energy_tables.dart` with `EnergyEntries`, `EnergyEntryTags`, `EnergySleeps`, `EnergySettingsTable` and the check constraints from `design.md`
    - Register them in `lib/database/app_database.dart`, set `schemaVersion` to 2, add the `from < 2` upgrade step and insert the settings row in `onCreate` and the upgrade
    - Run `dart run build_runner build`; dump `drift_schemas/drift_schema_v2.json`
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 15.4, 17.1, 17.2_

  - [x]* 1.2 Migration and backup tests
    - In `test/database/`: migrate a v1 database to v2 (rows kept, energy tables empty, settings row with defaults); Backup_Export round trip with energy rows; importing a v1 export leaves energy empty with default settings
    - _Requirements: 17.2, 17.3, 17.4_

  - [x] 1.3 Models and mappers
    - Create `lib/energy/data/energy_models.dart` (`EntryKind`, `EnergyEntry`, `SleepRecord`, `EnergySettings`, `EntryDraft`, `SleepDraft`, `LastValues`) and `energy_mappers.dart`
    - _Requirements: 3.1, 3.4, 5.3, 15.4_

  - [x] 1.4 Domain rules
    - Create `lib/energy/domain/energy_day.dart` (`energyDayOf`, `isMorningDue`, `lastValues`), `day_summary.dart`, `sleep_math.dart`, `tag_catalog.dart` (22 Tags, keys from `design.md`, labels from ARB), `energy_csv.dart`
    - _Requirements: 4.3, 5.1, 5.8, 5.9, 5.10, 7.4, 9.1, 9.2, 13.4, 13.5, 16.2, 16.3, 16.4_

  - [x]* 1.5 Domain property tests
    - In `test/energy/domain/`: **Property 5: Day summary uses only valued entries**, **Property 6: CSV round trip**, **Property 7: Last values**; plus unit tests for `sleepLength`, `isMorningDue`, `energyDayOf` at 03:59/04:00 and on DST dates, 22 unique tag keys
    - **Validates: Requirements 4.3, 7.4, 13.4, 13.5, 16.2, 16.3, 16.4**

  - [x] 1.6 Reminder slots
    - Create `lib/energy/domain/reminder_slots.dart` with `computeReminderSlots` per the contract in `design.md` (wall-clock grid, window, meetings, 15-minute gap after the newest Entry, Open_Sleep, disabled, morning flag, limit 13, horizon 48 h)
    - _Requirements: 6.6, 6.7, 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7, 10.9, 11.2_

  - [x]* 1.7 Slot property tests
    - **Property 1: Slots stay inside the window**, **Property 2: No slot during a meeting, after an entry, while asleep or when disabled**, **Property 3: Bounded and ordered**, **Property 4: Morning flag**
    - **Validates: Requirements 6.6, 6.7, 10.1, 10.2, 10.3, 10.4, 10.6, 10.7, 10.9, 11.2, 11.3**

- [x] 2. Service and strings
  - [x] 2.1 Strings
    - Add every `energy_` string (Module and page names, form titles and labels, scale labels, Tag and group labels in cs and en, notification texts, errors, snackbars, settings rows) to `lib/l10n/app_cs.arb` with descriptions and to `app_en.arb`; run `flutter gen-l10n`
    - _Requirements: 3.10, 11.1, 11.2, 11.7, 18.1_

  - [x] 2.2 EnergyService
    - Create `lib/energy/services/energy_service.dart` with the API in `design.md`: validation errors, morning completes or creates the Sleep, `goToSleep` creates or moves the Open_Sleep, `cancelSleep`, `saveUnchanged`, delete with undo snapshot (a Morning_Entry also deletes its Sleep), settings, streams
    - _Requirements: 3.2, 3.3, 3.7, 3.8, 4.8, 5.1, 5.12, 5.13, 6.2, 6.3, 6.4, 8.2, 8.4, 8.5, 15.3, 15.4_

  - [x]* 2.3 Service tests
    - In `test/energy/services/energy_service_test.dart` on an in-memory database with a fake Clock: every method above, constraint violations, one Open_Sleep at most, a second Morning_Entry for one day refused, undo restores Tags and Sleep
    - _Requirements: 3.2, 3.3, 3.7, 5.12, 5.13, 6.2, 6.3, 6.4, 8.4, 8.5_

  - [x] 2.4 Providers
    - Create `lib/energy/services/energy_providers.dart` with the providers in `design.md`, including `energyNotificationPluginProvider` and `energyL10nLoaderProvider` that `lib/startup.dart` overrides
    - Every page and the Record_Page card read streams, so a saved, edited or deleted Entry shows at once
    - _Requirements: 2.2, 2.4, 3.11, 13.1, 14.4_

- [x] 3. Checkpoint — Ensure all tests pass
  - Run the domain, service and database tests and `flutter analyze`; ask Martin if a rule is unclear

- [x] 4. Controls, icons, sound
  - [x] 4.1 Value_Slider and Scale_Picker
    - Create `lib/ui_kit/controls/value_slider.dart` and `scale_picker.dart` with the signatures in `design.md`; add the `mood` palette role to `lib/theme/tokens.dart` and every `ThemeDefinition`
    - _Requirements: 3.10, 4.4, 4.11, 4.12, 18.2, 18.3, 18.4, 18.5_

  - [x]* 4.2 Control tests
    - In `test/ui_kit/`: drag changes the value, semantics increase/decrease by 5, ghost tick drawn, optional empty state „nevyplněno“ and clear, Scale_Picker selection and labels, 44 px targets
    - _Requirements: 4.11, 4.12, 18.3, 18.4, 18.5_

  - [x] 4.3 Icons and sound
    - Add `assets/icons/bolt.svg` and `assets/icons/tag.svg` in the existing stroke style and register them in `IconAsset`
    - Create a short (≤ 5 s) two-tone chime `energy_reminder.wav` distinct from `reminder_sound.wav` and `alarm.caf`; add it to `ios/Runner/` as a Runner resource in `project.pbxproj` and to `assets/sounds/` (declared in `pubspec.yaml`) for the preview
    - _Requirements: 1.3, 9.3, 12.1, 12.2_

- [x] 5. Module and pages
  - [x] 5.1 Shell registration
    - Add the Destinations `energy`, `energyDay`, `energyHistory` and `Module.energy` per `design.md`; launchable `[time, quests, office, energy]`; Drawer section „Energie“; pages in `app_shell.dart`
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7_

  - [x] 5.2 Record_Page
    - Create `lib/energy/ui/screens/record_screen.dart` and `widgets/last_state_card.dart`: card, Grouped_List rows, bottom action column, night variant
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 2.8, 2.9, 2.10, 2.11, 6.5_

  - [x] 5.3 Sheets
    - Create `ui/widgets/time_chip.dart`, `tag_row.dart` and `ui/sheets/entry_sheet.dart`, `morning_sheet.dart`, `note_sheet.dart`, `tag_picker_sheet.dart`, `sleep_dialog.dart` per renders `04`–`10` and `14`, new and edit modes
    - _Requirements: 3.5, 3.6, 3.7, 3.9, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9, 4.10, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.10, 5.11, 5.13, 6.1, 7.1, 7.2, 7.3, 8.1, 8.3, 9.3, 9.4, 9.5, 9.6, 9.7, 9.8_

  - [x]* 5.4 Record and sheet widget tests
    - In `test/energy/ui/`: Record_Page empty/normal/night, „Nový záznam“ opens Morning_Sheet then Entry_Sheet, Entry_Sheet prefill and tick, defaults without history, „Beze změny“ disabled without history, keyboard closed on open, Morning_Sheet and Entry_Sheet fit 390 × 844 without scroll, Tag_Row chips and „+N“, Tag_Picker toggles and „Hotovo · N“, future time refused, sleep order refused
    - _Requirements: 2.2, 2.3, 2.7, 2.10, 3.7, 4.2, 4.3, 4.5, 4.6, 4.9, 5.4, 5.7, 5.10, 9.4, 9.6, 9.7_

  - [x] 5.5 Day_Page and chart
    - Create `ui/screens/day_screen.dart`, `widgets/day_summary_tiles.dart`, `widgets/energy_chart.dart` (CustomPainter, hit regions, semantics), `widgets/entry_list.dart` (tap to edit, swipe to delete with confirm and undo)
    - Header „+“ action adds an Entry on the shown day (now today, 12:00 in the past)
    - _Requirements: 8.1, 8.3, 8.4, 8.5, 13.1, 13.2, 13.3, 13.4, 13.6, 13.7, 13.8, 13.9, 13.10, 13.11, 13.12, 13.13, 13.14, 13.15, 13.16, 13.17_

  - [x] 5.6 Energy_History_Page
    - Create `ui/screens/energy_history_screen.dart` and `widgets/energy_month_grid.dart`; selecting a day and tapping its row shows the Day_Page via `selectedEnergyDayProvider`
    - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5, 14.6_

  - [x]* 5.7 Day and history widget tests
    - Empty state without zero averages, hint under 4 entries, next day disabled today, navigation across 31 Dec → 1 Jan, chart point tap shows the note, history month switch across a year, day row opens the Day_Page
    - _Requirements: 13.2, 13.3, 13.12, 13.13, 13.14, 14.4, 14.5, 14.6_

- [x] 6. Checkpoint — Ensure all tests pass
  - Run `scripts/check.sh`; regenerate and inspect the energy goldens in light and dark against `.design/energy-preview/renders/`

- [x] 7. Reminders, settings and export
  - [x] 7.1 Notification plumbing
    - Create `lib/energy/services/energy_notifications.dart` (ids, payloads, categories, `EnergyNotificationRouter`, `energyNotificationBackgroundHandler`, `EnergyBackgroundWriter`)
    - Extend `ReminderService.initialize` with `extraCategories`, `onOtherResponse`, `backgroundHandler`; add `appNotificationBackgroundHandler` to `lib/startup.dart` and wire everything there
    - _Requirements: 10.11, 11.3, 11.4, 11.5, 11.6_

  - [x] 7.2 EnergyReminderScheduler
    - Create `lib/energy/services/energy_reminder_scheduler.dart`: compute slots from settings, Open_Sleep, newest Entry, Meetings of the next 48 h; cancel the ids base..base+12 and schedule with the Energy_Sound, thread id and category; `nextReminder()`
    - Subscribe the triggers in `design.md` (startup, resume with time-zone refresh, data and settings streams, calendar changes, import) with a 500 ms debounce
    - _Requirements: 6.6, 10.1, 10.2, 10.4, 10.7, 10.8, 10.9, 10.10, 10.11, 11.1, 11.2, 12.1, 17.5_

  - [x]* 7.3 Scheduler and router tests
    - Fake plugin: scheduled ids within the Energy range, at most 13, sound and category per slot, cancel when disabled or asleep, reschedule on entry and calendar change; router saves Unchanged entries and sets `pendingEnergyOpenProvider` for open/tap
    - _Requirements: 10.2, 10.7, 10.8, 10.11, 11.4, 11.5_

  - [x] 7.4 Settings groups
    - Create `lib/energy/ui/energy_settings_groups.dart` (reminders switch, window picker with validation, interval segments, meetings switch, sound row with preview, CSV row) and pass it in `moduleGroups` from the Shell; ask for permission when enabling
    - Show the permission hint under the Připomínky row and on the Record_Page when notifications are not permitted
    - _Requirements: 2.5, 12.3, 12.4, 15.1, 15.2, 15.3, 15.5, 15.6_

  - [x] 7.5 CSV export
    - Wire the CSV row: `buildEnergyCsv` to a temp file `daylog-energie-YYYY-MM-DD.csv`, share with `share_plus`; snackbar when there are no Entries
    - _Requirements: 16.1, 16.5_

  - [x]* 7.6 Settings and export tests
    - Window end before start refused, interval segments persist, sound row plays the preview, CSV row with no Entries shows the message
    - _Requirements: 15.3, 15.4, 16.5_

- [x] 8. Architecture, goldens and app run
  - [x] 8.1 Architecture rule
    - Add `energy` to `test/architecture/feature_imports_test.dart` with the import rules from `design.md`
    - _Requirements: 17.1_

  - [x]* 8.2 Goldens
    - Add light and dark goldens for Record_Page (normal, night), Entry_Sheet, Morning_Sheet, Tag_Picker, Day_Page, history and the settings groups in `test/goldens/`
    - _Requirements: 18.2_

- [x] 9. Checkpoint — Ensure all tests pass
  - Run `scripts/check.sh`, start the Linux app (skill `sandbox-flutter-linux-run`), open the Energy_Module, add a morning and a daytime entry and look at the Day_Page

- [x] 10. Docs and release
  - [x] 10.1 Documentation
    - Update `README.md` and `FEATURES.md` (how to use the module, how to set up reminders, how to export CSV, how to back up and restore through the DayLog export)
    - Update `DOCS.md`: tables, notification ids and categories, the background action, how the Energy_Sound is bundled, and the known limits (at most 13 pending reminders, reminders stop if the App is not opened for longer than they cover, reminders resume at the window start after a forgotten morning, permission denied, iPhone-only checks)
    - Update `CLAUDE.md` (energy folder, the exception to the pure-move rule)
    - _Requirements: 6.7, 10.7, 11.4, 15.6, 16.1, 17.1, 17.3_

  - [x] 10.2 Release
    - Run `scripts/release.sh 1.1.0-dev.0` on a clean tree
    - _Requirements: 1.1_

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP.
- Spec `008-office-module` comes first; the Module_Launcher then shows four tiles.
- `lib/energy/` must not import `lib/time_tracking/`; the plugin and the localizations loader are injected by `lib/startup.dart` through provider overrides.
- iOS keeps at most 64 pending notifications: Recurring_Reminders take up to 50, the timer 1, the Energy_Reminders 13.
- No new package: the chart is a `CustomPainter`, sharing uses `share_plus`, the sound preview `audioplayers`.
- Not checkable in the sandbox, Martin checks on the iPhone: the Energy_Sound, actions with the App killed (background write), the morning variant, meeting skip, time-zone change, the share sheet.
- `.design/energy-preview/README.md` is the agreed source; where a render and a requirement differ, the requirement wins.
