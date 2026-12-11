import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/layout/grouped_list.dart';
import '../../data/energy_models.dart';
import 'energy_format.dart';
import 'tag_row.dart';

/// The last state on the Record page: when it was, its energy in large figures
/// with a meter, the mood, the focus and the Tags.
class LastStateCard extends StatelessWidget {
  const LastStateCard({super.key, required this.entry, required this.now});

  final EnergyEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final energy = entry.energy ?? 0;
    final focus = entry.focus;
    return Container(
      key: const ValueKey<String>('last-state-card'),
      padding: const EdgeInsets.all(Space.s20),
      decoration: _cardDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.energy_lastCaption(timeText(context, entry.recordedAt)).toUpperCase(),
                  style: context.bodyText.labelSmall?.copyWith(color: p.textFaint),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.s12, vertical: Space.s4),
                decoration: BoxDecoration(color: p.tone, borderRadius: BorderRadius.circular(Radii.control)),
                child: Text(
                  agoText(l, now.difference(entry.recordedAt)),
                  style: context.bodyText.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: p.textDim),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                label: l.energy_energy,
                value: l.energy_percent(energy),
                excludeSemantics: true,
                child: Text.rich(
                  TextSpan(
                    text: '$energy',
                    style: context.displayText.displayLarge?.copyWith(
                      fontSize: Metrics.energyFigure,
                      height: 1,
                    ),
                    children: [
                      TextSpan(
                        text: ' %',
                        style: context.displayText.titleLarge?.copyWith(color: p.textDim),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l.energy_moodValue(entry.mood ?? 0),
                    style: context.displayText.displayMedium?.copyWith(color: p.mood),
                  ),
                  Text(l.energy_moodLabel, style: context.bodyText.bodySmall?.copyWith(color: p.textDim)),
                ],
              ),
            ],
          ),
          const SizedBox(height: Space.s12),
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: Stack(
              children: [
                Container(height: Metrics.sliderTrack, color: p.tone),
                FractionallySizedBox(
                  widthFactor: energy / 100,
                  child: Container(height: Metrics.sliderTrack, color: p.brass),
                ),
              ],
            ),
          ),
          if (focus != null || entry.tagKeys.isNotEmpty) ...[
            const SizedBox(height: Space.s12),
            Wrap(
              spacing: Space.s8,
              runSpacing: Space.s6,
              children: [
                for (final tag in selectedTags(entry.tagKeys)) TagBadge(tag),
                if (focus != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Space.s10, vertical: Space.s4),
                    decoration: BoxDecoration(color: p.tone, borderRadius: BorderRadius.circular(Radii.tag)),
                    child: Text(
                      l.energy_focusChip(focus),
                      style: context.bodyText.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The card of a record page without an entry: an invitation instead of the last state.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({super.key, required this.icon, required this.title, this.body, this.child});

  final String icon;
  final String title;
  final String? body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      key: const ValueKey<String>('empty-card'),
      padding: const EdgeInsets.all(Space.s24),
      decoration: _cardDecoration(p),
      child: Column(
        children: [
          IconTile(icon, size: Metrics.dialogIcon + Space.s16),
          const SizedBox(height: Space.s16),
          Text(title, textAlign: TextAlign.center, style: context.displayText.titleLarge),
          if (body != null) ...[
            const SizedBox(height: Space.s8),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: context.bodyText.bodyLarge?.copyWith(color: p.textDim),
            ),
          ],
          if (child != null) ...[const SizedBox(height: Space.s16), child!],
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration(AppPalette p) => BoxDecoration(
  color: p.card,
  borderRadius: BorderRadius.circular(Radii.tile),
  border: Border.all(color: p.boardLine, width: Metrics.hairline),
);
