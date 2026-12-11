import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/app_buttons.dart';
import '../../../ui_kit/sheet/app_dialog.dart';
import '../widgets/energy_format.dart';

/// The time of day [picked] as the latest moment at or before [now]: yesterday when it is still ahead today.
DateTime latestBefore(DateTime now, TimeOfDay picked) {
  final today = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
  return today.isAfter(now) ? DateTime(now.year, now.month, now.day - 1, picked.hour, picked.minute) : today;
}

/// "Jdeš spát?": asks for the time of falling asleep, prefilled with [initial] (now by default).
/// Returns the chosen start, or null when cancelled.
Future<DateTime?> showSleepDialog(BuildContext context, {DateTime? initial}) =>
    showAppDialog<DateTime>(context, builder: (_) => SleepDialog(initial: initial));

class SleepDialog extends ConsumerStatefulWidget {
  const SleepDialog({super.key, this.initial});

  final DateTime? initial;

  @override
  ConsumerState<SleepDialog> createState() => _SleepDialogState();
}

class _SleepDialogState extends ConsumerState<SleepDialog> {
  late DateTime _start = widget.initial ?? ref.read(clockProvider).now();

  Future<void> _pick() async {
    final now = ref.read(clockProvider).now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
      helpText: AppLocalizations.of(context).energy_timePickerHelp,
    );
    if (picked != null) setState(() => _start = latestBefore(now, picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    return Dialog(
      backgroundColor: p.sheet,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.dialog)),
      insetPadding: const EdgeInsets.all(Space.s24),
      child: Padding(
        padding: const EdgeInsets.all(Space.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(l.energy_sleepDialogTitle, style: context.displayText.headlineMedium),
            ),
            const SizedBox(height: Space.s8),
            Text(
              l.energy_sleepDialogBody,
              style: context.bodyText.bodyLarge?.copyWith(color: p.textDim),
            ),
            const SizedBox(height: Space.s16),
            Semantics(
              button: true,
              label: l.energy_sleepDialogTime,
              value: timeText(context, _start),
              excludeSemantics: true,
              onTap: _pick,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pick,
                child: Container(
                  key: const ValueKey<String>('sleep-dialog-time'),
                  constraints: const BoxConstraints(minHeight: Metrics.buttonHeight),
                  padding: const EdgeInsets.symmetric(horizontal: Space.s16),
                  decoration: BoxDecoration(
                    color: p.field,
                    borderRadius: BorderRadius.circular(Radii.field),
                    border: Border.all(color: p.boardLine, width: Metrics.hairline),
                  ),
                  child: Row(
                    children: [
                      Text(
                        l.energy_sleepDialogTime,
                        style: context.bodyText.bodyMedium?.copyWith(color: p.textDim),
                      ),
                      const Spacer(),
                      Text(
                        timeText(context, _start),
                        style: context.displayText.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: Space.s10),
                      AppIcon(IconAsset.clock, color: p.text),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.s20),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: AppButton.tonal(
                    label: l.common_cancel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: Space.s12),
                Expanded(
                  flex: 3,
                  child: AppButton.primary(
                    label: l.energy_goodNight,
                    icon: IconAsset.moon,
                    onPressed: () => Navigator.of(context).pop(_start),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
