# Implementation Plan: Office Module

## Overview

Merge the Calendar and Notes Modules into the Office_Module „Kancelář“ in `lib/shell/`, add the Briefcase_Icon, make
the Module_Launcher handle an odd tile count and rename the Drawer_Section caption. Destinations, data and Deep_Links
stay. Tests are Flutter unit and widget tests plus regenerated goldens; the reference is `.design/office-preview/`.

## Tasks

- [x] 1. Module and strings
  - [x] 1.1 Strings
    - Add `shell_moduleOffice` (Kancelář / Office) with a description in `lib/l10n/app_cs.arb` and in `app_en.arb`
    - Rename `shell_drawerSectionOrganization` to `shell_drawerSectionOffice` with the values Kancelář / Office in both files; run `flutter gen-l10n`
    - _Requirements: 1.3, 4.1, 4.3_

  - [x] 1.2 Briefcase_Icon
    - Create `assets/icons/briefcase.svg` in the stroke style of `calendar.svg` (26 × 26, stroke 1.8, round caps)
    - Add `IconAsset.briefcase` to `lib/ui_kit/common/app_icon.dart`
    - _Requirements: 1.4_

  - [x] 1.3 Office_Module
    - In `lib/shell/module.dart` replace `calendar` and `notes` with `office([Destination.calendar, Destination.notes])`; `launchable = [time, quests, office]`
    - Make `icon` and `label` switch on the Module (Office_Module: `IconAsset.briefcase`, `shell_moduleOffice`; others as before)
    - Update every reference to `Module.calendar` / `Module.notes` in `lib/` and `test/`
    - _Requirements: 1.1, 1.2, 1.5, 1.6, 2.1, 2.4, 5.1, 5.2, 5.3, 5.5_

  - [x]* 1.4 Unit tests
    - In `test/shell/destination_test.dart`: Module order, Office_Module pages, `Destination.calendar.module == Module.office`, `switchTo(Module.office)` restores the last page, calendar ↔ notes keeps the Previous_Module, `daylog://calendar` and `daylog://notes` resolve
    - _Requirements: 1.1, 1.2, 5.1, 5.2, 5.5_

- [x] 2. Launcher and Drawer
  - [x] 2.1 Module_Launcher rows
    - Add `launcherRows` to `lib/shell/module_launcher.dart` and build the grid from it; a single trailing Module gets a full-width row
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

  - [x] 2.2 Drawer_Section
    - In `lib/shell/app_drawer.dart` use `shell_drawerSectionOffice` with `[Module.office]`
    - _Requirements: 4.1, 4.2_

  - [x]* 2.3 Widget tests
    - Module_Bar in the Office_Module shows two tabs and switches pages (`test/shell/module_bar_test.dart`)
    - Launcher shows three tiles, Kancelář full width with „Kalendář · Poznámky“; `launcherRows` for 3 and 4 Modules
    - Drawer shows „Kancelář“ and not „Organizace“; Shortcut_Guide lists calendar and notes under „Kancelář“
    - _Requirements: 2.1, 2.2, 2.3, 3.1, 3.2, 3.3, 3.4, 4.1, 4.3, 5.4_

- [x] 3. Checkpoint — Ensure all tests pass
  - Regenerate the goldens that show the Calendar or Notes Module_Bar, inspect them, run `scripts/check.sh`, then start the Linux app and open Kancelář

- [x] 4. Documentation
  - [x] 4.1 Docs
    - Update `FEATURES.md`, `DOCS.md` (module list, drawer sections) and `CLAUDE.md` where they name the Calendar and Notes Modules; refresh the README screenshots that show the module bar of Calendar or Notes
    - _Requirements: 1.1, 4.1_

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP.
- Do not rename `Destination.calendar` or `Destination.notes`: their names are the Deep_Links and the stored Last_Location.
- Spec `009-energy-module` adds the fourth Module after this one; keep `launcherRows` general.
- Follow the guard tests: no literal colours, spacing or durations in UI code, no icon fonts.
