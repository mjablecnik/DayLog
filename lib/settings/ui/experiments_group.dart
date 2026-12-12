import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui_preferences.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../ui_kit/common/app_segmented.dart';
import '../../ui_kit/common/settings_group.dart';
import '../../ui_kit/layout/grouped_list.dart';

class ExperimentsGroup extends ConsumerWidget {
  const ExperimentsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final prefs = ref.watch(uiPreferencesProvider);
    final notifier = ref.read(uiPreferencesProvider.notifier);

    return SettingsGroup(
      label: strings.settings_groupExperiments,
      child: GroupedList(
        children: [
          ListRow(
            title: strings.settings_moduleButtonSide,
            trailing: SizedBox(
              width: Metrics.settingsControlWidth,
              child: AppSegmented<ModuleButtonSide>(
                options: [
                  SegmentedOption(
                    value: ModuleButtonSide.left,
                    label: strings.settings_moduleButtonLeft,
                  ),
                  SegmentedOption(
                    value: ModuleButtonSide.right,
                    label: strings.settings_moduleButtonRight,
                  ),
                ],
                selected: prefs.moduleButtonSide,
                onChanged: notifier.setModuleButtonSide,
              ),
            ),
          ),
          ListRow(
            title: strings.settings_drawerEnabled,
            trailing: Switch(
              value: prefs.drawerEnabled,
              onChanged: notifier.setDrawerEnabled,
            ),
          ),
        ],
      ),
    );
  }
}
