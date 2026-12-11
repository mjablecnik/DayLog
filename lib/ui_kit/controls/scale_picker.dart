import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import 'choice_chip.dart' show tintFill;

/// The colour family of a [ScalePicker].
enum ScaleTone { accent, mood }

/// A 1-5 segmented control of five square buttons with the labels of its two
/// ends under it. Each option is a selectable button for a screen reader.
class ScalePicker extends StatelessWidget {
  const ScalePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
    this.tone = ScaleTone.accent,
    this.showLabels = true,
  });

  final int? value;
  final ValueChanged<int> onChanged;

  /// The label of option 1, for example "1 · mizerná".
  final String minLabel;

  /// The label of option 5.
  final String maxLabel;
  final ScaleTone tone;

  /// False where the labels are drawn elsewhere (the sleep card).
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.bodyText;
    final color = tone == ScaleTone.mood ? p.mood : p.brass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var n = 1; n <= 5; n++) ...[
              if (n > 1) const SizedBox(width: Space.s8),
              Expanded(
                child: _Option(
                  number: n,
                  selected: value == n,
                  color: color,
                  semanticLabel: switch (n) {
                    1 => '$n $minLabel',
                    5 => '$n $maxLabel',
                    _ => '$n',
                  },
                  onTap: () => onChanged(n),
                ),
              ),
            ],
          ],
        ),
        if (showLabels)
          Padding(
            padding: const EdgeInsets.only(top: Space.s4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(minLabel, style: text.bodySmall?.copyWith(color: p.textFaint)),
                Text(maxLabel, style: text.bodySmall?.copyWith(color: p.textFaint)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.number,
    required this.selected,
    required this.color,
    required this.semanticLabel,
    required this.onTap,
  });

  final int number;
  final bool selected;
  final Color color;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: ValueKey<String>('scale-option-$number'),
          height: Metrics.touchTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tintFill(color, p.card, 0.18) : p.card,
            borderRadius: BorderRadius.circular(Radii.control),
            border: Border.all(
              color: selected ? color : p.boardLine,
              width: selected ? Metrics.focusBorder : Metrics.hairline,
            ),
          ),
          child: Text(
            '$number',
            style: context.bodyText.titleMedium?.copyWith(
              color: selected ? p.text : p.textDim,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
