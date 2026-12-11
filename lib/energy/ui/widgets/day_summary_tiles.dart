import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../domain/day_summary.dart';

/// The four tiles of the Day_Summary: the count, the average energy, the
/// highest and lowest energy and the average mood.
class DaySummaryTiles extends StatelessWidget {
  const DaySummaryTiles({super.key, required this.summary});

  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final figure = context.displayText.displaySmall?.copyWith(fontWeight: FontWeight.w800);
    final small = context.displayText.titleMedium?.copyWith(color: p.textDim);
    final mood = NumberFormat('0.0', l.localeName).format(summary.avgMood);
    return Row(
      key: const ValueKey<String>('day-summary'),
      children: [
        _Tile(
          figure: Text('${summary.count}', style: figure),
          caption: l.energy_summaryEntries(summary.count).trim(),
        ),
        const SizedBox(width: Space.s8),
        _Tile(
          figure: Text.rich(TextSpan(text: '${summary.avgEnergy}', style: figure, children: [TextSpan(text: ' %', style: small)])),
          caption: l.energy_summaryAverage,
        ),
        const SizedBox(width: Space.s8),
        _Tile(
          figure: Text.rich(TextSpan(text: '${summary.maxEnergy}', style: figure, children: [TextSpan(text: '/${summary.minEnergy}', style: small)])),
          caption: l.energy_summaryMaxMin,
        ),
        const SizedBox(width: Space.s8),
        _Tile(figure: Text(mood, style: figure), caption: l.energy_summaryMood),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.figure, required this.caption});

  final Widget figure;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.s10, vertical: Space.s12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: p.boardLine, width: Metrics.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: figure),
            const SizedBox(height: Space.s2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(caption, maxLines: 1, style: context.bodyText.bodySmall?.copyWith(color: p.textDim)),
            ),
          ],
        ),
      ),
    );
  }
}
