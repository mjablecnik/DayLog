import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../ui_providers.dart';
import '../../ui_kit/common/app_icon.dart';
import '../../ui_kit/layout/grouped_list.dart';
import '../../ui_kit/common/export_option.dart';
import '../../ui_kit/common/snackbar_host.dart';
import '../../ui_kit/sheet/menu_sheet.dart';

/// Row in the Data group: saves all app data into one JSON file and opens the
/// share sheet. When Modules offer [extraOptions], a menu first asks which
/// export to make. Ignores taps while an export is running.
class ExportRow extends ConsumerStatefulWidget {
  const ExportRow({super.key, this.extraOptions = const <ExportOption>[]});

  final List<ExportOption> extraOptions;

  @override
  ConsumerState<ExportRow> createState() => _ExportRowState();
}

class _ExportRowState extends ConsumerState<ExportRow> {
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    // The share sheet anchors on this row on iPad.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final l = AppLocalizations.of(context);
    final failed = l.settings_exportFailed;
    // -1 is the complete backup, 0.. index the extra options.
    var choice = -1;
    if (widget.extraOptions.isNotEmpty) {
      final picked = await showMenuSheet<int>(
        context,
        title: l.settings_exportTitle,
        items: [
          (value: -1, label: l.settings_exportBackup, icon: IconAsset.upload, destructive: false),
          for (var i = 0; i < widget.extraOptions.length; i++)
            (
              value: i,
              label: widget.extraOptions[i].label(context),
              icon: widget.extraOptions[i].icon,
              destructive: false,
            ),
        ],
      );
      if (picked == null || !mounted) return;
      choice = picked;
    }
    setState(() => _busy = true);
    try {
      if (choice < 0) {
        await ref.read(exportServiceProvider).shareExport(origin: origin);
      } else {
        await widget.extraOptions[choice].run(context, ref, origin);
      }
    } catch (_) {
      if (mounted) showAppSnack(context, failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListRow(
      title: strings.settings_exportTitle,
      leading: const IconTile(IconAsset.upload),
      showChevron: true,
      onTap: _busy ? null : _export,
    );
  }
}
