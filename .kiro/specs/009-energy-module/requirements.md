# Requirements Document

## Introduction

The Energy_Module is a new DayLog Module for Martin's personal experiment: several times a day he records how much
energy he has, his mood and focus, and what changed; in the morning he also records how he slept. The App reminds him
at a regular interval, skips reminders during meetings in the DayLog Calendar and stays silent at night. A day view
shows the course of the day as a chart with a summary, and a month calendar opens any past day. The data can be
exported to CSV. The values are Martin's own rating and the App never presents them as a health measurement.

The feature starts from the brief `.design/energy-preview/ENERGY_MAP_brief.pdf`; everything agreed with Martin on
2026-12-11 is in `.design/energy-preview/README.md`, which wins over the brief. The visual reference is
`.design/energy-preview/renders/{dark,light}/01-…16-*.png`. This is the first DayLog feature that neither TimeLog nor
QuestLog had; it gets an explicit exception from the "pure move" rule in `CLAUDE.md`. It ships as version
`1.1.0-dev.0`.

It depends on spec `008-office-module` (the launchable Modules Time, Quests, Office_Module and the odd/even launcher
layout). It adds the feature folder `lib/energy/`, two controls in `lib/ui_kit/controls/`, icons, tables and a
migration in `lib/database/`, Shell wiring in `lib/shell/` and `lib/startup.dart`, and small hooks in the
notification plumbing of `lib/time_tracking/services/`. Out of scope: weekly or monthly charts, analyses or
recommendations, Apple Health and watches, the iPhone system calendar, editing the Tag catalog in the App, more than
one user. Project location: `/workspace/DayLog`.

## Glossary

- **App**: The DayLog Flutter app at `/workspace/DayLog`.
- **Shell**: The root screen in `lib/shell/app_shell.dart` with the Module_Bar, the Module_Launcher and the Drawer.
- **Energy_Module**: The new Module „Energie“ (English „Energy“) with the Module_Pages Record_Page, Day_Page and Energy_History_Page.
- **Record_Page**: The Module_Page „Záznam“ (English „Record“), the home of the Energy_Module.
- **Day_Page**: The Module_Page „Den“ (English „Day“) with the Day_Summary, the Energy_Chart and the Entry_List of one Energy_Day.
- **Energy_History_Page**: The Module_Page „Historie“ (English „History“) with a month calendar.
- **Energy_Day**: The day an Entry belongs to: the Board_Day of `lib/core/board_day.dart`, which starts at 04:00 local time.
- **Entry**: One stored record with a Recorded_Time; its kind is Check_Entry, Morning_Entry or Note_Entry.
- **Recorded_Time**: The local date and time an Entry describes, with its UTC offset; prefilled with now and editable.
- **Check_Entry**: An Entry with Energy, Mood, optional Focus, optional Note_Text and optional Tags.
- **Morning_Entry**: An Entry saved from the Morning_Sheet: a Check_Entry plus a linked Sleep, at most one per Energy_Day.
- **Note_Entry**: An Entry with Note_Text and optional Tags and no values.
- **Energy**: An integer 0–100 (%), 0 meaning „úplně bez energie“ and 100 „plná energie“.
- **Mood**: An integer 1–5, 1 meaning „mizerná“ and 5 „skvělá“.
- **Focus**: An optional integer 0–100 (%), 0 meaning „nesoustředím se“ and 100 „plně soustředěný“.
- **Note_Text**: Free multiline text of an Entry.
- **Last_Values**: The Energy, Mood and Focus of the newest Entry with values before now.
- **Sleep**: One night: Sleep_Start, Wake_Time, Sleep_Quality and Night_Wakeups.
- **Sleep_Start**: The local time Martin went to sleep; may be unknown.
- **Wake_Time**: The local time Martin woke up.
- **Sleep_Quality**: An integer 1–5, 1 meaning „mizerně“ and 5 „výborně“.
- **Night_Wakeups**: A count 0 or more of times Martin woke up in the night; 0 by default.
- **Open_Sleep**: A Sleep with a Sleep_Start and no Wake_Time yet; it exists between „Jdu spát“ and the next Morning_Entry.
- **Tag**: One item of the fixed Tag_Catalog, stored by a stable key.
- **Tag_Catalog**: The 23 Tags in five groups listed in Requirement 9.
- **Tag_Row**: The single „Štítky“ row of a form that shows the selected Tags and opens the Tag_Picker.
- **Tag_Picker**: The sheet that shows the whole Tag_Catalog for selection.
- **Entry_Sheet**: The App_Sheet for a new or edited Check_Entry.
- **Morning_Sheet**: The App_Sheet for a new or edited Morning_Entry.
- **Note_Sheet**: The App_Sheet for a new or edited Note_Entry.
- **Sleep_Dialog**: The confirmation dialog of „Jdu spát“.
- **Time_Chip**: A tappable chip showing a time (and on edit a date) that opens a picker.
- **Value_Slider**: The new 0–100 slider control in `lib/ui_kit/controls/value_slider.dart`.
- **Scale_Picker**: The new 1–5 segmented control in `lib/ui_kit/controls/scale_picker.dart`.
- **Energy_Settings**: The stored reminder settings: Reminders_Enabled, Reminder_Window, Reminder_Interval, Respect_Meetings.
- **Reminders_Enabled**: On or off; on by default.
- **Reminder_Window**: The daily time range in which Energy_Reminders fire; 08:00–21:00 by default.
- **Reminder_Interval**: 30, 45, 60, 90 or 120 minutes; 60 by default.
- **Respect_Meetings**: On or off; on by default.
- **Meeting**: An occurrence of a Calendar event with a start and an end time (not an all-day event).
- **Energy_Reminder**: A local notification that asks for a new Entry.
- **Reminder_Slot**: A planned time of an Energy_Reminder.
- **Reminder_Scheduler**: The component that computes Reminder_Slots and schedules the Energy_Reminders.
- **Unchanged_Action**: The action „Beze změny“ that saves a Check_Entry with the Last_Values at the current time.
- **Energy_Sound**: The bundled notification sound of Energy_Reminders, different from every other DayLog sound.
- **Day_Summary**: Count of Entries with values, average, highest and lowest Energy and average Mood of one Energy_Day.
- **Energy_Chart**: The chart of one Energy_Day on the Day_Page.
- **Entry_List**: The chronological list of all Entries of one Energy_Day on the Day_Page.
- **CSV_Export**: The export of all Entries and Sleeps to a CSV file.
- **Module**, **Module_Page**, **Module_Bar**, **Module_Button**, **Module_Launcher**, **Drawer**, **Drawer_Section**, **Deep_Link**: As in specs `005-module-navigation` and `008-office-module`.
- **App_Sheet**, **Grouped_List**, **List_Row**, **Segmented_Control**: As in spec `004-design-system`.
- **Settings_Page**: The screen in `lib/settings/ui/settings_screen.dart`.
- **Shortcut_Guide**: The Settings screen that lists the Deep_Links with their Module (`lib/settings/ui/shortcut_screen.dart`).
- **Board_Day**: As in `lib/core/board_day.dart`: the logical day from 04:00 to 04:00 local time.
- **Calendar**: The DayLog calendar feature in `lib/calendar/` and its events.
- **Recurring_Reminder**: The existing reminders of the Time module (`lib/time_tracking/services/recurring_reminder_service.dart`).
- **Backup_Export**: The existing JSON export and import of the whole database (`lib/database/export/`, `lib/database/import/`).

## Requirements

### Requirement 1: Energy module and navigation

**User Story:** As Martin, I want energy tracking as its own module, so that it is one tap away and does not clutter the rest of the app.

#### Acceptance Criteria

1. THE App SHALL define the launchable Modules in this order: Time, Quests, Office_Module, Energy_Module.
2. THE Energy_Module SHALL have the Module_Pages Record_Page, Day_Page and Energy_History_Page, in this order, labelled „Záznam“, „Den“, „Historie“ (English „Record“, „Day“, „History“).
3. THE Energy_Module SHALL be named „Energie“ (English „Energy“) and use a new lightning-bolt icon.
4. THE Module_Launcher SHALL show the four Module tiles in a two-column grid, the Energy_Module tile with the subtitle „Záznam · Den · Historie“.
5. THE Drawer SHALL show a Drawer_Section „Energie“ (English „Energy“) after the Kancelář section with the rows Záznam, Den and Historie.
6. WHEN the App opens the Deep_Link `daylog://energy`, THE Shell SHALL show the Record_Page.
7. THE App SHALL offer the Deep_Links of the Day_Page and the Energy_History_Page in the Shortcut_Guide under the Module name „Energie“.

### Requirement 2: Record page

**User Story:** As Martin, I want the energy home to show where I stand and put the actions under my thumb, so that recording takes seconds.

#### Acceptance Criteria

1. THE Record_Page SHALL show a header with the title „Energie“ and the current date.
2. WHEN an Entry with values exists, THE Record_Page SHALL show a card with its time, the time since it in words, its Energy in large figures with a meter, its Mood as „N / 5“, its Focus when set and its Tags.
3. IF no Entry with values exists, THEN THE Record_Page SHALL show an empty card that invites the first Entry instead of the last state.
4. THE Record_Page SHALL show under the card a Grouped_List with the time of the next Energy_Reminder and the Reminder_Window, and a row with today's Entry count, average Energy and sleep length that opens the Day_Page of today.
5. IF Reminders_Enabled is off, THEN THE Record_Page SHALL show „Připomínky vypnuté“ in place of the next Energy_Reminder time.
6. THE Record_Page SHALL place its actions at the bottom of the page above the Module_Bar: the primary button „Nový záznam“ directly above the Module_Bar and the two buttons „Poznámka“ and „Jdu spát“ side by side directly above it.
7. WHEN „Nový záznam“ is tapped, THE App SHALL open the Morning_Sheet if the current Energy_Day has no Entry with values, and the Entry_Sheet otherwise.
8. WHEN „Poznámka“ is tapped, THE App SHALL open the Note_Sheet.
9. WHEN „Jdu spát“ is tapped, THE App SHALL open the Sleep_Dialog.
10. WHILE an Open_Sleep exists, THE Record_Page SHALL show a night card „Dobrou noc“ with the Sleep_Start as a Time_Chip and the note that reminders are silenced, and the bottom actions „Vstávám · ranní záznam“ (primary), „Poznámka“ and „Zrušit spánek“.
11. WHEN „Vstávám · ranní záznam“ is tapped, THE App SHALL open the Morning_Sheet.

### Requirement 3: Entry values and time

**User Story:** As Martin, I want every entry to carry consistent scales and an exact time I can correct, so that the data stays comparable.

#### Acceptance Criteria

1. THE App SHALL store Energy as an integer from 0 to 100, Mood as an integer from 1 to 5 and Focus as an integer from 0 to 100 or no value.
2. THE App SHALL require Energy and Mood for every Check_Entry and Morning_Entry.
3. THE App SHALL require a non-blank Note_Text for every Note_Entry.
4. THE App SHALL store the Recorded_Time of an Entry as a local date and time together with its UTC offset, and its creation and last change times.
5. WHEN a form opens for a new Entry, THE App SHALL prefill the Recorded_Time with the current time.
6. WHEN the Time_Chip of a form is tapped, THE App SHALL let Martin change the date and the time, so that a forgotten Entry can be added later.
7. IF the chosen Recorded_Time is later than now, THEN THE App SHALL refuse to save and show „Čas nemůže být v budoucnu“.
8. WHEN a form is saved, THE App SHALL create a new Entry and never overwrite an earlier Entry, except in the edit forms.
9. WHEN an Entry is saved, THE App SHALL close the form and show a confirmation snackbar „Záznam uložen“ (or „Poznámka uložena“).
10. THE App SHALL always show the scale labels of Energy, Mood and Focus next to their controls.
11. WHEN an Entry is saved, edited or deleted, THE App SHALL update the Record_Page, the Day_Page and the Energy_History_Page at once, without a manual refresh.

### Requirement 4: Check entry sheet

**User Story:** As Martin, I want the daytime form to start where I was and fit on one screen, so that an update takes ten seconds.

#### Acceptance Criteria

1. THE Entry_Sheet SHALL show, top to bottom: the title „Jak se teď cítíš?“ with the Time_Chip and a close action, a Value_Slider for Energy, a Scale_Picker for Mood, a Value_Slider for Focus labelled „nepovinné“, the Tag_Row, a multiline Note_Text field „Co se změnilo?“ and the buttons „Beze změny“ and „Uložit“.
2. THE Entry_Sheet SHALL fit on one screen of a 390 × 844 logical pixel phone without scrolling while the keyboard is closed.
3. WHEN the Entry_Sheet opens for a new Check_Entry, THE Entry_Sheet SHALL prefill Energy, Mood and Focus with the Last_Values.
4. WHEN the Entry_Sheet opens for a new Check_Entry, THE Value_Slider for Energy SHALL mark the last Energy with a tick and show „naposledy N %“.
5. IF there are no Last_Values, THEN THE Entry_Sheet SHALL start Energy at 50, Mood at 3 and Focus empty.
6. THE Entry_Sheet SHALL NOT open the keyboard by itself.
7. THE Note_Text field SHALL start two lines high, grow with its text to about six lines and then scroll inside, with Enter inserting a new line.
8. WHEN „Beze změny“ is tapped, THE App SHALL save a Check_Entry with the Last_Values, the shown Recorded_Time, the entered Note_Text and the selected Tags.
9. IF there are no Last_Values, THEN THE Entry_Sheet SHALL disable „Beze změny“.
10. WHEN „Uložit“ is tapped, THE App SHALL save a Check_Entry with the shown values.
11. WHILE Focus has no value, THE Value_Slider for Focus SHALL show an empty track with the text „nevyplněno“, and a touch on the track SHALL set a value.
12. WHILE Focus has a value, THE Value_Slider for Focus SHALL offer a clear action that removes the value.

### Requirement 5: Morning entry and sleep card

**User Story:** As Martin, I want one short morning form that also records my sleep, so that the night is part of the day's data.

#### Acceptance Criteria

1. THE App SHALL store an Entry saved from the Morning_Sheet as the Morning_Entry of its Energy_Day and link it to a Sleep.
2. THE Morning_Sheet SHALL show, top to bottom: the title „Dobré ráno“ with the date and a close action, a sleep card, a Value_Slider for Energy, a Scale_Picker for Mood, a Value_Slider for Focus, a multiline Note_Text field „Jak se dnes cítíš?“ and the button „Uložit ráno“.
3. THE sleep card SHALL show the Sleep_Start and the Wake_Time as two Time_Chips joined by an arrow, the computed sleep length, a Scale_Picker for Sleep_Quality with the labels „1 mizerně · 5 výborně“ and a stepper „Vzbudil ses v noci“ for Night_Wakeups.
4. THE Morning_Sheet SHALL fit on one screen of a 390 × 844 logical pixel phone without scrolling while the keyboard is closed.
5. THE Morning_Sheet SHALL NOT show the Tag_Row.
6. WHEN the Morning_Sheet opens, THE Morning_Sheet SHALL prefill the Wake_Time with the current time and the Sleep_Start with the Sleep_Start of the Open_Sleep.
7. IF there is no Open_Sleep, THEN THE Morning_Sheet SHALL show the Sleep_Start chip as „Doplnit“ and allow saving without it.
8. THE App SHALL compute the sleep length as the time from Sleep_Start to Wake_Time and SHALL NOT let Martin type it.
9. IF the Sleep_Start is unknown, THEN THE App SHALL show no sleep length.
10. IF the Sleep_Start is not before the Wake_Time, THEN THE Morning_Sheet SHALL refuse to save and show „Usnutí musí být před probuzením“.
11. THE Morning_Sheet SHALL start Night_Wakeups at 0 and Sleep_Quality at 3.
12. WHEN „Uložit ráno“ is tapped, THE App SHALL save the Morning_Entry and complete the Open_Sleep (or create a Sleep) with the shown Wake_Time, Sleep_Quality and Night_Wakeups.
13. IF the Energy_Day of the shown Wake_Time already has a Morning_Entry, THEN THE Morning_Sheet SHALL refuse to save and show „Ranní záznam pro tento den už existuje“.

### Requirement 6: Going to sleep

**User Story:** As Martin, I want to tap „Jdu spát“ in the evening, so that the app knows when I fell asleep and leaves me alone at night.

#### Acceptance Criteria

1. THE Sleep_Dialog SHALL show the title „Jdeš spát?“, the text that the time of falling asleep is saved and no reminder comes until morning, a time field prefilled with now, and the buttons „Zrušit“ and „Dobrou noc“.
2. WHEN „Dobrou noc“ is tapped, THE App SHALL create an Open_Sleep with the shown Sleep_Start.
3. IF an Open_Sleep already exists, THEN THE App SHALL replace its Sleep_Start instead of creating a second one.
4. WHEN „Zrušit spánek“ is tapped on the night card, THE App SHALL delete the Open_Sleep.
5. WHEN the Sleep_Start Time_Chip of the night card is tapped, THE App SHALL let Martin change the Sleep_Start.
6. WHILE an Open_Sleep exists, THE Reminder_Scheduler SHALL schedule no Energy_Reminder before the first start of the Reminder_Window after its Sleep_Start (08:00 by default).
7. IF an Open_Sleep still exists at that start of the Reminder_Window, THEN THE Reminder_Scheduler SHALL schedule the Energy_Reminders from it in the morning variant, so that the first reminder of the day comes at the window start and a forgotten morning entry does not silence the App for good.

### Requirement 7: Note entries

**User Story:** As Martin, I want to write down how I feel at any moment without rating anything, so that I capture thoughts when they come.

#### Acceptance Criteria

1. THE Note_Sheet SHALL show the title „Poznámka“ with the Time_Chip and a close action, a focused multiline Note_Text field, the Tag_Row and the button „Uložit poznámku“.
2. WHEN the Note_Sheet opens, THE Note_Sheet SHALL open the keyboard.
3. IF the Note_Text is blank, THEN THE Note_Sheet SHALL disable „Uložit poznámku“.
4. THE App SHALL NOT count Note_Entries in the Day_Summary, the Last_Values or the Morning_Entry rule.

### Requirement 8: Editing and deleting

**User Story:** As Martin, I want to fix or remove a wrong entry, so that the data stays true.

#### Acceptance Criteria

1. WHEN an Entry in the Entry_List is tapped, THE App SHALL open its form (Entry_Sheet, Morning_Sheet or Note_Sheet) titled „Upravit záznam“ with its stored values, a date and a time Time_Chip and the buttons „Smazat“ and „Uložit“.
2. WHEN an edited Entry is saved, THE App SHALL update it and its last change time.
3. WHEN „Smazat“ is tapped or an Entry_List row is swiped left and its delete action tapped, THE App SHALL ask for confirmation before deleting.
4. WHEN the deletion is confirmed, THE App SHALL delete the Entry, its Tags and, for a Morning_Entry, its Sleep.
5. WHEN an Entry is deleted, THE App SHALL show a snackbar with an undo action that restores it.

### Requirement 9: Tags

**User Story:** As Martin, I want optional tags that stay out of the way, so that I can mark coffee or a meeting with one tap without a cluttered form.

#### Acceptance Criteria

1. THE Tag_Catalog SHALL contain, in this order: Jídlo a pití — ☕ Káva, 🍵 Čaj, 🥤 Energetický nápoj, 🍽 Jídlo, 🥪 Svačina, 🍰 Sladké, 💧 Voda, 🍺 Alkohol; Pohyb — 🏋️ Fitness, 🏃 Sport, 💃 Tanec, 🚶 Procházka / venku; Tělo — 😴 Šlofík, 🤕 Bolest / nemoc, 🧘 Odpočinek; Práce a lidi — 💻 Soustředěná práce, 🤔 Přemýšlení, 👥 Schůzka, 🫂 Setkání s přáteli, 😤 Stres; Volno — 📺 TV, 🎮 Hry na PC, 📱 Mobil / sociální sítě.
2. THE App SHALL give every Tag an English label as well and store Tags by a stable key, never by label.
3. THE Tag_Row SHALL be one 52 logical pixel row with a tag icon, the text „Štítky · nepovinné“ when nothing is selected, and a chevron.
4. WHILE Tags are selected, THE Tag_Row SHALL show at most two selected Tags as chips followed by „+N“ for the rest.
5. WHEN the Tag_Row is tapped, THE App SHALL open the Tag_Picker over the form.
6. THE Tag_Picker SHALL show every Tag of the Tag_Catalog under its group caption on one screen without scrolling or collapsing, and the button „Hotovo · N“ with the number of selected Tags.
7. WHEN a Tag is tapped in the Tag_Picker, THE Tag_Picker SHALL toggle its selection.
8. WHEN „Hotovo“ is tapped, THE App SHALL return to the form with the selection.

### Requirement 10: Reminder scheduling

**User Story:** As Martin, I want regular reminders inside my waking hours that avoid meetings and nights, so that I record often without being disturbed.

#### Acceptance Criteria

1. WHILE Reminders_Enabled is on, THE Reminder_Scheduler SHALL place Reminder_Slots every Reminder_Interval from the start of the Reminder_Window up to and including its end, on every day.
2. WHILE Reminders_Enabled is off, THE Reminder_Scheduler SHALL schedule no Energy_Reminder and cancel the scheduled ones.
3. THE Reminder_Scheduler SHALL NOT schedule a Reminder_Slot outside the Reminder_Window.
4. WHILE Respect_Meetings is on, THE Reminder_Scheduler SHALL drop every Reminder_Slot that falls at or after the start and before the end of a Meeting.
5. THE Reminder_Scheduler SHALL ignore all-day Calendar events.
6. THE Reminder_Scheduler SHALL drop the Reminder_Slots that fall less than 15 minutes after the newest Entry with values.
7. THE Reminder_Scheduler SHALL keep at most 13 Energy_Reminders scheduled at a time, the earliest ones.
8. WHEN the App starts or returns to the foreground, an Entry or Sleep changes, the Energy_Settings change, a Calendar event changes or the device time zone changes, THE Reminder_Scheduler SHALL recompute and reschedule the Energy_Reminders.
9. THE Reminder_Scheduler SHALL compute Reminder_Slots in local wall-clock time, so that a daylight-saving change keeps them on the same clock times.
10. WHEN an Energy_Reminder fires while an earlier one is still delivered, THE App SHALL replace the earlier one so that at most one Energy_Reminder is shown.
11. THE Reminder_Scheduler SHALL use notification identifiers that never collide with the timer notification or the Recurring_Reminders of the Time module.

### Requirement 11: Reminder content and actions

**User Story:** As Martin, I want to answer a reminder right from the notification, so that an unchanged state costs me one tap.

#### Acceptance Criteria

1. THE Energy_Reminder SHALL have the title „Jak se teď cítíš?“ and the body „Naposledy N % (HH:MM). Co se změnilo?“ with the Last_Values at scheduling time.
2. IF the Energy_Day of a Reminder_Slot has no Entry with values at scheduling time, THEN THE Energy_Reminder SHALL have the title „Dobré ráno“ and the body „Jak ses vyspal? Přidej ranní záznam.“ and offer only the action „Zapsat“.
3. THE Energy_Reminder SHALL offer the actions „Beze změny“ and „Zapsat“ when the Energy_Day has an Entry with values.
4. WHEN the Unchanged_Action of an Energy_Reminder is chosen, THE App SHALL save a Check_Entry with the Last_Values and the time of the action without opening the App.
5. WHEN „Zapsat“ is chosen or the Energy_Reminder is tapped, THE App SHALL open the Record_Page with the Entry_Sheet, or with the Morning_Sheet when the current Energy_Day has no Entry with values.
6. THE Energy_Reminder SHALL NOT create an Entry or set any value by itself.
7. THE App SHALL define the English texts of the Energy_Reminder in the English ARB file and use the language of the App.

### Requirement 12: Reminder sound

**User Story:** As Martin, I want the energy reminder to sound different from other DayLog notifications, so that I know what it wants before I look.

#### Acceptance Criteria

1. THE Energy_Reminder SHALL play the Energy_Sound.
2. THE Energy_Sound SHALL be a bundled sound file of at most 5 seconds that differs from the timer alarm and the Recurring_Reminder sound.
3. THE Energy_Settings group SHALL show the row „Zvuk připomínky“ with the sound name „Kapka“.
4. WHEN the row „Zvuk připomínky“ is tapped, THE App SHALL play the Energy_Sound once.

### Requirement 13: Day page

**User Story:** As Martin, I want to see how a day went, so that I can notice patterns in my energy.

#### Acceptance Criteria

1. THE Day_Page SHALL show one Energy_Day, today by default, with a header of its weekday name or „Dnes“ for today, its full date, and previous and next day buttons.
2. WHILE the shown Energy_Day is today, THE Day_Page SHALL disable the next day button.
3. WHEN the previous or next day button is tapped, THE Day_Page SHALL show the adjacent Energy_Day, also across month and year boundaries.
4. THE Day_Page SHALL show the Day_Summary as four tiles: the count of Entries with values, the average Energy, the highest and lowest Energy, and the average Mood with one decimal place.
5. THE Day_Page SHALL compute the Day_Summary only from the Check_Entries and Morning_Entries of the shown Energy_Day.
6. WHEN the shown Energy_Day has a Sleep, THE Day_Page SHALL show a line with the sleep length, the Sleep_Quality and the Night_Wakeups.
7. THE Energy_Chart SHALL draw each Entry with values as a point at its Recorded_Time on a time axis and at its Energy on a 0–100 axis, the Morning_Entry as a hollow point.
8. THE Energy_Chart SHALL link the points in time order only with a faint dotted line and SHALL NOT draw values between them.
9. THE Energy_Chart SHALL draw the Mood of each Entry as a bar in a strip under the Energy axis.
10. THE Energy_Chart SHALL draw each Meeting of the Energy_Day as a shaded band and each Entry with Note_Text as a marker under the strip, Note_Entries in the accent colour.
11. THE Energy_Chart time axis SHALL span from 06:00 to 22:00, extended to the hour before the first or after the last Entry when they fall outside.
12. WHEN a point or marker of the Energy_Chart is tapped, THE Day_Page SHALL show its time, values and Note_Text.
13. WHEN the shown Energy_Day has fewer than 4 Entries with values, THE Day_Page SHALL show the hint „N záznamy nemusí vystihnout celý den.“ under the chart.
14. IF the shown Energy_Day has no Entry with values, THEN THE Day_Page SHALL show an empty state „Tento den nemá záznamy“ with the button „Přidat záznam“ and SHALL NOT show zero averages.
15. WHEN „Přidat záznam“ is tapped on a past Energy_Day, THE App SHALL open the Entry_Sheet with the Recorded_Time on that day at 12:00.
16. THE Day_Page SHALL show the Entry_List under the chart: every Entry of the Energy_Day oldest first, with its time, Energy, Mood, Focus when set, Tags, Note_Text and, for the Morning_Entry, the sleep length.
17. THE Day_Page SHALL offer an add action in its header on every Energy_Day that opens the Entry_Sheet with the Recorded_Time on the shown day (now for today, 12:00 for a past day).

### Requirement 14: History calendar

**User Story:** As Martin, I want a month calendar of my records, so that I can open any past day.

#### Acceptance Criteria

1. THE Energy_History_Page SHALL show one month as a grid of weeks starting on Monday, with the month and year in the header and previous and next month buttons.
2. THE Energy_History_Page SHALL draw each day with Entries with values as a raised cell with a bar whose length and opacity grow with the average Energy of that day.
3. THE Energy_History_Page SHALL outline today and draw the selected day filled with the accent colour.
4. WHEN a day is tapped, THE Energy_History_Page SHALL select it and show under the grid a row with its date, Entry count, average Energy and average Mood.
5. WHEN that row is tapped, THE Shell SHALL show the Day_Page for that day.
6. WHEN the month buttons are tapped, THE Energy_History_Page SHALL switch months across year boundaries.

### Requirement 15: Energy settings

**User Story:** As Martin, I want to set the reminder interval, hours and meeting behaviour, so that the reminders fit my day.

#### Acceptance Criteria

1. THE Settings_Page SHALL show an Energy group „Energie · připomínky“ with the rows: Připomínky (switch for Reminders_Enabled), Aktivní okno (the Reminder_Window, opening a start and end time picker), Interval (a Segmented_Control 30 min, 45 min, 1 h, 1,5 h, 2 h), Nerušit při schůzkách (switch for Respect_Meetings, subtitle „události z Kalendáře s časem“) and Zvuk připomínky.
2. THE Settings_Page SHALL show a group „Energie · data“ with the row „Exportovat do CSV“.
3. IF the Reminder_Window end is not later than its start, THEN THE App SHALL refuse it and show „Konec musí být po začátku“.
4. THE App SHALL store the Energy_Settings in the database, so that they survive a restart and are part of the Backup_Export.
5. WHEN Reminders_Enabled is turned on and notifications are not permitted, THE App SHALL ask for the notification permission.
6. IF notifications are not permitted, THEN THE Settings_Page SHALL show under the Připomínky row the hint „Notifikace nejsou povolené v nastavení iPhonu“ and THE Record_Page SHALL show it in place of the next Energy_Reminder time.

### Requirement 16: CSV export

**User Story:** As Martin, I want my energy data as a CSV file, so that I can analyse it elsewhere and keep a copy.

#### Acceptance Criteria

1. WHEN „Exportovat do CSV“ is tapped, THE App SHALL create a UTF-8 CSV file named `daylog-energie-YYYY-MM-DD.csv` and open the system share sheet with it.
2. THE CSV_Export SHALL contain one row per Entry, oldest first, with the columns `recorded_at` (ISO 8601 with offset), `energy_day`, `kind`, `energy`, `mood`, `focus`, `note`, `tags`, `sleep_start`, `wake_time`, `sleep_minutes`, `sleep_quality`, `night_wakeups`, `created_at`, `updated_at`.
3. THE CSV_Export SHALL write `kind` as `check`, `morning` or `note`, Tags as their stable keys joined by `;`, and an empty field for a missing value.
4. THE CSV_Export SHALL quote fields per RFC 4180, so that commas, quotes and line breaks in Note_Text survive.
5. IF there is no Entry, THEN THE App SHALL show „Zatím nejsou žádné záznamy“ and SHALL NOT create a file.

### Requirement 17: Storage and backup

**User Story:** As Martin, I want the energy data kept safely with the rest of DayLog, so that nothing is lost on restart, update or phone change.

#### Acceptance Criteria

1. THE App SHALL store Entries, Tags of Entries, Sleeps and Energy_Settings in the DayLog database, so that they survive closing and restarting the App.
2. WHEN a database of the previous schema version is opened, THE App SHALL add the Energy tables by a migration step without changing existing data.
3. THE Backup_Export SHALL include the Energy tables.
4. WHEN a Backup_Export without Energy tables is imported, THE App SHALL leave the Energy tables empty and keep default Energy_Settings.
5. WHEN a Backup_Export is imported, THE Reminder_Scheduler SHALL reschedule the Energy_Reminders.

### Requirement 18: Language, themes and accessibility

**User Story:** As Martin, I want the module to look and read like the rest of DayLog, so that it feels native in both languages and themes.

#### Acceptance Criteria

1. THE App SHALL take every user-facing text of the Energy_Module from the ARB files in Czech and English, with keys prefixed `energy_`.
2. THE Energy_Module SHALL use the colours of the active theme in the light and the dark mode and follow `.design/energy-preview/renders/` in both.
3. THE Value_Slider SHALL expose its value in percent and support increase and decrease semantics actions in steps of 5.
4. THE Scale_Picker SHALL expose each option as a selectable button with its number and, for the end options, its label.
5. THE Energy_Module SHALL give every tappable element a touch target of at least 44 × 44 logical pixels.
