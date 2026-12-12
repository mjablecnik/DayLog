import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../ui_kit/common/app_icon.dart';
import '../../ui_kit/common/export_option.dart';
import '../../ui_kit/common/snackbar_host.dart';
import '../domain/energy_csv.dart';
import '../services/energy_providers.dart';

/// The CSV export of all Energy entries, offered in the Settings export menu.
final ExportOption energyExportOption = ExportOption(
  label: (context) => AppLocalizations.of(context).energy_settingsExport,
  icon: IconAsset.download,
  run: _exportCsv,
);

Future<void> _exportCsv(BuildContext context, WidgetRef ref, Rect? origin) async {
  final l = AppLocalizations.of(context);
  try {
    final entries = await ref.read(energyServiceProvider).allEntries();
    if (entries.isEmpty) {
      if (context.mounted) showAppSnack(context, l.energy_exportEmpty);
      return;
    }
    final now = ref.read(clockProvider).now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await ref.read(energyCsvSharerProvider)('daylog-energie-$date.csv', buildEnergyCsv(entries), origin);
  } catch (_) {
    if (context.mounted) showAppSnack(context, l.energy_exportFailed);
  }
}
