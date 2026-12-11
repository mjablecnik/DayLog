# Design Document: Office Module

## Overview

The Shell already models Modules as groups of Destinations (`Module.pages`), and the Module_Bar, the Drawer and the
Shortcut_Guide derive everything from that list. Merging Calendar and Notes is therefore a change of the `Module`
enum plus three small follow-ups: a Module name that is no longer the label of its first page, a Module_Launcher that
copes with an odd number of tiles, and a renamed Drawer_Section caption.

**Key design decisions:**
- **Destinations stay**: `Destination.calendar` and `Destination.notes` keep their names, so Deep_Links, the stored
  Last_Location and Home Screen shortcuts keep working without a migration.
- **Module name from its own string**: `Module.label` switches on the Module instead of reading `pages.first`; the
  Office_Module has the new string `shell_moduleOffice`.
- **Odd tile count**: the Module_Launcher draws a trailing single tile at full width. With spec 009 the count becomes
  four and the rule no longer applies, but it keeps the launcher safe for any count.
- **Caption rename by value and key**: the ARB key `shell_drawerSectionOrganization` is renamed to
  `shell_drawerSectionOffice`, so no string named "organization" survives.

## Components and Interfaces

### 1. Module (`lib/shell/module.dart`)

```dart
enum Module {
  time([Destination.timer, Destination.history, Destination.statistics]),
  quests([Destination.quests, Destination.missions]),
  office([Destination.calendar, Destination.notes]),
  settings([Destination.settings]);

  static const launchable = [time, quests, office];

  /// The Module icon: its own asset for the Office_Module, else the first page icon.
  String get icon;

  /// The Module name: `shell_moduleOffice` for the Office_Module, else the first page label.
  String label(AppLocalizations strings);
}
```

`Destination.module` keeps deriving the Module from `pages`, so `Destination.calendar.module == Module.office`.

### 2. Icon (`assets/icons/briefcase.svg`, `lib/ui_kit/common/app_icon.dart`)

A 26 × 26 viewBox stroke icon matching the others (`stroke-width="1.8"`, round caps and joins, `currentColor`): a
rounded case body, a handle on top and a waist line with a small clasp, as drawn in
`.design/office-preview/index.html` (`#i-case`). Registered as `IconAsset.briefcase = 'briefcase'`.

### 3. Module_Launcher (`lib/shell/module_launcher.dart`)

The grid loop builds rows of two; when one Module is left over it is drawn alone in a full-width row. The tile
widget itself does not change; at full width its content stays left-aligned as in the reference render.

```dart
/// Splits [modules] into rows of at most two, the last row holding one Module when the count is odd.
List<List<Module>> launcherRows(List<Module> modules);
```

### 4. Drawer (`lib/shell/app_drawer.dart`)

The third `section(...)` call becomes `section(strings.shell_drawerSectionOffice, const [Module.office])`. Rows are
still one per Module_Page, so Kalendář and Poznámky stay listed.

### 5. Strings (`lib/l10n/app_cs.arb`, `lib/l10n/app_en.arb`)

| Key | cs | en |
|---|---|---|
| `shell_moduleOffice` (new) | Kancelář | Office |
| `shell_drawerSectionOffice` (renamed from `shell_drawerSectionOrganization`) | Kancelář | Office |

Each key has a description in `app_cs.arb`. Run `flutter gen-l10n` afterwards.

### 6. Shortcut_Guide (`lib/shell/app_shell.dart` `_shortcutTargets`)

No code change: it already uses `module.label(l)`, which now yields „Kancelář“ for calendar and notes.

## Error Handling

No new error paths. An unknown stored Last_Location still falls back to the Timer page (spec 005, Requirement 5.4).

## Testing Strategy

Flutter unit and widget tests (`flutter_test`), goldens with `--update-goldens`.

- `test/shell/destination_test.dart`: every Destination in exactly one Module (existing test, now with three
  launchable Modules); `switchTo(Module.office)` restores the last page; calendar ↔ notes keeps the Previous_Module;
  Deep_Links `calendar` and `notes` resolve to the Office_Module.
- `test/shell/module_bar_test.dart`: in the Office_Module the bar shows two tabs; tapping Poznámky shows notes.
- Launcher widget test (in `test/shell/app_shell_test.dart`): three tiles, the Kancelář tile spans the width and
  shows „Kalendář · Poznámky“; `launcherRows` for 3 and 4 Modules.
- Drawer: caption „Kancelář“ present, „Organizace“ absent.
- Goldens: regenerate those that show the Module_Bar of Calendar or Notes (`test/goldens/calendar_golden_test.dart`,
  `test/goldens/screens_golden_test.dart`) and inspect the new images.
- `scripts/check.sh` must pass; run the Linux app once and open Kancelář (skill `sandbox-flutter-linux-run`).
