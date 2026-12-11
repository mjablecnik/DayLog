# Requirements Document

## Introduction

DayLog has two Modules with a single page each: Calendar (Kalendář) and Notes (Poznámky). Each takes a tile in the
Module_Launcher and a lone tab in the Module_Bar, and switching between them always goes through the
Module_Launcher. On 2026-12-11 Martin decided to merge them into one Module named **Kancelář** (English: Office) with
two Module_Pages, Kalendář and Poznámky, and to rename the Drawer section „Organizace“ to „Kancelář“. The change is
done before the Energy module (spec `009-energy-module`), which then adds the fourth Module tile.

The change is limited to the Shell (`lib/shell/`), one new icon, the ARB files and the tests and goldens that show the
Module_Bar or the Module_Launcher. The Calendar and Notes pages themselves, their data, the Deep_Links
`daylog://calendar` and `daylog://notes`, the stored Last_Location and the Home Screen shortcuts do not change.

The visual reference is `.design/office-preview/` (start with `renders/*/01-drawer.png`, `02-launcher.png`,
`04-calendar.png`; `03-launcher4.png` shows the state after spec 009). It builds on spec `005-module-navigation`;
where they differ, this spec wins. Project location: `/workspace/DayLog`.

## Glossary

- **App**: The DayLog Flutter app at `/workspace/DayLog`.
- **Shell**: The root screen in `lib/shell/app_shell.dart` with the Module_Bar, the Module_Launcher and the Drawer.
- **Module**: The enum in `lib/shell/module.dart`: a named group of Destinations with an icon.
- **Office_Module**: The new Module „Kancelář“ (English „Office“) with the Module_Pages Kalendář (calendar) and Poznámky (notes).
- **Destination**: The enum in `lib/shell/destination.dart`; one page of the App.
- **Module_Page**: A Destination shown as a tab of its Module.
- **Module_Bar**: The bottom bar of the Shell (`lib/shell/module_bar.dart`).
- **Module_Button**: The square button at the edge of the Module_Bar that shows the current Module icon and opens the Module_Launcher.
- **Previous_Module**: As defined in spec `005-module-navigation`: the Module that was current before the current one in this session.
- **Module_Launcher**: The bottom sheet that lists the launchable Modules as tiles (`lib/shell/module_launcher.dart`).
- **Drawer**: The side panel of the Shell (`lib/shell/app_drawer.dart`), a list of Module_Pages in sections.
- **Drawer_Section**: A captioned group of rows in the Drawer.
- **Shortcut_Guide**: The Settings screen that lists Deep_Links with their Module (`lib/settings/ui/shortcut_screen.dart`).
- **Deep_Link**: A URL `daylog://<destination>` that opens a Destination.
- **Last_Location**: The Destination shown when the App was last left, stored on the device by name.
- **Briefcase_Icon**: The new icon asset `assets/icons/briefcase.svg`, registered as `IconAsset.briefcase`.

## Requirements

### Requirement 1: Office module

**User Story:** As Martin, I want Calendar and Notes in one module, so that I can switch between them with one tap and the module list stays short.

#### Acceptance Criteria

1. THE App SHALL define the launchable Modules in this order: Time, Quests, Office_Module.
2. THE Office_Module SHALL have the Module_Pages Kalendář (calendar) and Poznámky (notes), in this order.
3. THE Office_Module SHALL be named „Kancelář“ in Czech and „Office“ in English.
4. THE Office_Module SHALL use the Briefcase_Icon, drawn in the stroke style of the other icons in `assets/icons/`.
5. THE App SHALL NOT keep separate Calendar and Notes Modules.
6. THE App SHALL take the name of a Module from its own string, so that a Module name may differ from the label of its first Module_Page.

### Requirement 2: Module bar in the Office module

**User Story:** As Martin, I want tabs for Calendar and Notes at the bottom, so that switching between them is one tap.

#### Acceptance Criteria

1. WHILE a Module_Page of the Office_Module is shown, THE Module_Bar SHALL show the Module_Button with the Briefcase_Icon and two tabs, Kalendář and Poznámky.
2. WHEN the Kalendář or Poznámky tab is tapped, THE Shell SHALL show that Module_Page.
3. THE Module_Bar SHALL lay out the two tabs by the existing rule for Modules with more than one Module_Page.
4. THE Module_Button SHALL announce the Office_Module name „Kancelář“ in its semantics label.

### Requirement 3: Module launcher

**User Story:** As Martin, I want the launcher to show the office as one tile, so that the list matches the new modules.

#### Acceptance Criteria

1. THE Module_Launcher SHALL show the tiles Časovač, Questy and Kancelář.
2. THE Office_Module tile SHALL show the Briefcase_Icon, the name „Kancelář“ and the subtitle „Kalendář · Poznámky“.
3. IF the number of launchable Modules is odd, THEN THE Module_Launcher SHALL draw the last tile across the full width of the grid.
4. IF the number of launchable Modules is even, THEN THE Module_Launcher SHALL draw every tile in the two-column grid.
5. WHEN the Office_Module tile is tapped, THE Shell SHALL show the last shown Module_Page of the Office_Module, or Kalendář when none was shown in this session.

### Requirement 4: Drawer

**User Story:** As Martin, I want the drawer section to carry the same name as the module, so that the two places agree.

#### Acceptance Criteria

1. THE Drawer SHALL caption the Drawer_Section that holds Kalendář and Poznámky „Kancelář“ in Czech and „Office“ in English.
2. THE Drawer SHALL keep the rows Kalendář and Poznámky in that Drawer_Section, in this order.
3. THE App SHALL NOT show the caption „Organizace“ or „Organization“ anywhere.

### Requirement 5: Links, location and shortcuts

**User Story:** As Martin, I want my links, shortcuts and last position to keep working, so that the merge costs me nothing.

#### Acceptance Criteria

1. WHEN the App opens `daylog://calendar`, THE Shell SHALL show Kalendář in the Office_Module.
2. WHEN the App opens `daylog://notes`, THE Shell SHALL show Poznámky in the Office_Module.
3. WHEN the stored Last_Location is calendar or notes, THE Shell SHALL show that Module_Page in the Office_Module at start.
4. THE Shortcut_Guide SHALL list the calendar and notes links with the Module name „Kancelář“.
5. WHEN the Shell switches between Kalendář and Poznámky, THE Shell SHALL keep the Previous_Module unchanged, as for any switch inside one Module.
