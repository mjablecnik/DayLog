import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../common/app_icon.dart';

/// A 0-100 slider with its label, the value in percent, a ghost tick for the
/// previous value and the two scale labels always visible.
///
/// An [optional] slider with a null value draws an empty track with the text
/// [unsetText]; a touch on the track sets a value, and a small clear button
/// puts it back to null. The keyboard and screen readers step by 5.
class ValueSlider extends StatelessWidget {
  const ValueSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.minLabel,
    required this.maxLabel,
    this.ghost,
    this.hint,
    this.optional = false,
    this.optionalText,
    this.unsetText,
    this.step = 5,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final int? ghost;
  final String label;
  final String minLabel;
  final String maxLabel;

  /// Small text between the label and the value, for example "naposledy 66 %".
  final String? hint;
  final bool optional;

  /// The "nepovinné" mark after the label of an optional slider.
  final String? optionalText;

  /// Shown instead of the value while an optional slider is empty.
  final String? unsetText;
  final int step;

  /// The value under a touch, snapped to the nearest multiple of [step].
  static int valueAt(double dx, double width, {int step = 5}) =>
      ((dx / width * 100 / step).round() * step).clamp(0, 100);

  /// The value one step of [delta] from [from]; a value off the grid (an old
  /// one) lands on it. Stays within 0-100.
  static int _stepped(int from, int delta) {
    final size = delta.abs();
    final next = delta > 0
        ? (from ~/ size + 1) * size
        : (from % size == 0 ? from - size : (from ~/ size) * size);
    return next.clamp(0, 100);
  }

  void _step(int delta) => onChanged(_stepped(value ?? 50, delta));

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final text = context.bodyText;
    final current = value;
    final percent = current == null ? null : l.energy_percent(current);
    return Semantics(
      container: true,
      slider: true,
      label: label,
      value: percent ?? unsetText ?? '',
      // An empty slider steps from the middle, as `_step` does.
      increasedValue: l.energy_percent(_stepped(current ?? 50, step)),
      decreasedValue: l.energy_percent(_stepped(current ?? 50, -step)),
      onIncrease: () => _step(step),
      onDecrease: () => _step(-step),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text.rich(
                TextSpan(
                  text: label,
                  style: text.titleLarge,
                  children: [
                    if (optional && optionalText != null)
                      TextSpan(
                        text: ' · $optionalText',
                        style: text.bodySmall?.copyWith(color: p.textDim),
                      ),
                  ],
                ),
              ),
              if (hint != null)
                Expanded(
                  child: Text(
                    hint!,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: p.textDim),
                  ),
                )
              else
                const Spacer(),
              if (percent != null)
                Text(
                  percent,
                  style: context.displayText.titleLarge?.copyWith(color: p.brassText),
                )
              else if (unsetText != null)
                Text(unsetText!, style: text.bodySmall?.copyWith(color: p.textFaint)),
              if (optional && current != null)
                Semantics(
                  button: true,
                  label: l.energy_clearValue,
                  excludeSemantics: true,
                  onTap: () => onChanged(null),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(null),
                    child: SizedBox(
                      key: const ValueKey<String>('value-slider-clear'),
                      width: Metrics.touchTarget,
                      height: Metrics.touchTarget,
                      child: Center(
                        child: AppIcon(IconAsset.close, size: Metrics.iconSmall, color: p.textDim),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(
            height: Metrics.touchTarget,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                void touch(double dx) => onChanged(valueAt(dx, width, step: step));
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => touch(d.localPosition.dx),
                        onHorizontalDragStart: (d) => touch(d.localPosition.dx),
                        onHorizontalDragUpdate: (d) => touch(d.localPosition.dx),
                        child: CustomPaint(
                          painter: _SliderPainter(
                            value: current,
                            ghost: ghost,
                            track: p.tone,
                            trackLine: p.lineStrong,
                            fill: p.brass,
                            thumbFill: p.sheet,
                            ghostColor: p.textDim,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel, style: text.bodySmall?.copyWith(color: p.textFaint)),
              Text(maxLabel, style: text.bodySmall?.copyWith(color: p.textFaint)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliderPainter extends CustomPainter {
  _SliderPainter({
    required this.value,
    required this.ghost,
    required this.track,
    required this.trackLine,
    required this.fill,
    required this.thumbFill,
    required this.ghostColor,
  });

  final int? value;
  final int? ghost;
  final Color track, trackLine, fill, thumbFill, ghostColor;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final radius = Metrics.sliderTrack / 2;
    final trackRect = RRect.fromLTRBR(0, centerY - radius, size.width, centerY + radius, Radius.circular(radius));
    canvas.drawRRect(trackRect, Paint()..color = track);
    canvas.drawRRect(
      trackRect,
      Paint()
        ..color = trackLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = Metrics.hairline,
    );
    final thumbRadius = Metrics.sliderThumb / 2;
    // The thumb centre stays inside the track, so the thumb never leaves the box.
    double xOf(int v) => thumbRadius + (size.width - Metrics.sliderThumb) * v / 100;
    if (ghost != null) {
      final x = xOf(ghost!);
      canvas.drawLine(
        Offset(x, centerY - Metrics.sliderGhostTick / 2),
        Offset(x, centerY + Metrics.sliderGhostTick / 2),
        Paint()
          ..color = ghostColor
          ..strokeWidth = Metrics.focusBorder
          ..strokeCap = StrokeCap.round,
      );
    }
    final v = value;
    if (v == null) return;
    final x = xOf(v);
    canvas.drawRRect(
      RRect.fromLTRBR(0, centerY - radius, x, centerY + radius, Radius.circular(radius)),
      Paint()..color = fill,
    );
    canvas.drawCircle(Offset(x, centerY), thumbRadius, Paint()..color = thumbFill);
    canvas.drawCircle(
      Offset(x, centerY),
      thumbRadius - Metrics.thumbBorder / 2,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = Metrics.thumbBorder,
    );
  }

  @override
  bool shouldRepaint(_SliderPainter old) =>
      old.value != value ||
      old.ghost != ghost ||
      old.track != track ||
      old.fill != fill ||
      old.thumbFill != thumbFill;
}
