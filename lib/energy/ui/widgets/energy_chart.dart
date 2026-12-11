import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../core/event_type.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../data/energy_models.dart';
import '../../domain/reminder_slots.dart' show MeetingSpan;
import 'energy_format.dart';

/// The hours the time axis covers: 06:00 to 22:00, widened to the hour before
/// the first and after the last entry when they fall outside.
({int start, int end}) chartHours(List<EnergyEntry> entries, DateTime day) {
  var start = 6;
  var end = 22;
  for (final entry in entries) {
    final t = entry.recordedAt;
    final hours = t.difference(DateTime(day.year, day.month, day.day)).inMinutes / 60;
    if (hours < start) start = hours.floor();
    if (hours > end) end = hours.ceil();
  }
  return (start: math.max(start, 0), end: math.min(math.max(end, start + 1), 28));
}

/// Where a point or marker of the chart is, for the tap and the screen reader.
class ChartHit {
  const ChartHit(this.entry, this.center, this.radius);

  final EnergyEntry entry;
  final Offset center;
  final double radius;
}

const double _leftAxis = 36;
const double _rightPad = 8;
const double _topPad = 12;
const double _plotHeight = 150;
const double _stripGap = 12;
const double _stripHeight = 40;
const double _markerGap = 8;
const double _markerSize = 14;
const double _labelRow = 26;
const double _pointRadius = 6.5;
const double _moodBarWidth = 8;
const double _hitRadius = 22;

/// The chart of one Energy_Day: energy points at their real times with only a
/// faint dotted line in the order, mood bars in a strip, Calendar meetings as
/// shaded bands and notes as markers under the strip.
class EnergyChart extends StatefulWidget {
  const EnergyChart({super.key, required this.day, required this.entries, this.meetings = const []});

  final DateTime day;
  final List<EnergyEntry> entries;
  final List<MeetingSpan> meetings;

  static double get height => _topPad + _plotHeight + _stripGap + _stripHeight + _markerGap + _markerSize + _labelRow;

  @override
  State<EnergyChart> createState() => _EnergyChartState();
}

class _EnergyChartState extends State<EnergyChart> {
  EnergyEntry? _selected;

  late _Geometry _geometry = _Geometry(widget.day, widget.entries, Size.zero);

  void _tap(Offset position) {
    ChartHit? best;
    var bestDistance = double.infinity;
    for (final hit in _geometry.hits) {
      final distance = (hit.center - position).distance;
      if (distance <= math.max(hit.radius, _hitRadius) && distance < bestDistance) {
        best = hit;
        bestDistance = distance;
      }
    }
    setState(() => _selected = best?.entry);
  }

  @override
  void didUpdateWidget(EnergyChart old) {
    super.didUpdateWidget(old);
    if (_selected != null && !widget.entries.any((e) => e.id == _selected!.id)) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final text = context.bodyText;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, EnergyChart.height);
        _geometry = _Geometry(widget.day, widget.entries, size);
        final selected = _selected;
        final selectedHit = selected == null ? null : _geometry.hits.where((h) => h.entry.id == selected.id).firstOrNull;
        return SizedBox(
          height: EnergyChart.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey<String>('energy-chart'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => _tap(d.localPosition),
                  child: CustomPaint(
                    painter: _ChartPainter(
                      geometry: _geometry,
                      meetings: widget.meetings,
                      day: widget.day,
                      selectedId: selected?.id,
                      colors: _ChartColors.of(p),
                      labelStyle: text.bodySmall!.copyWith(color: p.textFaint),
                      meetingColor: p.eventColor(EventType.meeting),
                      semantics: (size) => [
                        for (final hit in _geometry.hits)
                          CustomPainterSemantics(
                            rect: Rect.fromCircle(center: hit.center, radius: _hitRadius),
                            properties: SemanticsProperties(
                              textDirection: Directionality.of(context),
                              label: hit.entry.hasValues
                                  ? l.energy_chartPoint(timeText(context, hit.entry.recordedAt), hit.entry.energy!, hit.entry.mood!)
                                  : l.energy_chartNoteMarker(timeText(context, hit.entry.recordedAt)),
                              button: true,
                              onTap: () => setState(() => _selected = hit.entry),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (selected != null && selectedHit != null)
                Positioned(
                  left: (selectedHit.center.dx - 90).clamp(0.0, math.max(0.0, size.width - 180)),
                  top: math.max(0, selectedHit.center.dy - 76),
                  width: 180,
                  child: _Popover(entry: selected),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Popover extends StatelessWidget {
  const _Popover({required this.entry});

  final EnergyEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    return Container(
      key: const ValueKey<String>('chart-popover'),
      padding: const EdgeInsets.all(Space.s10),
      decoration: BoxDecoration(
        color: p.sheet,
        borderRadius: BorderRadius.circular(Radii.control),
        border: Border.all(color: p.lineStrong, width: Metrics.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(timeText(context, entry.recordedAt), style: context.bodyText.titleMedium),
          if (entry.hasValues)
            Text(
              l.energy_popoverValues(entry.energy!, entry.mood!),
              style: context.bodyText.bodySmall?.copyWith(color: p.textDim),
            ),
          if (entry.hasNote) Text(entry.note!, maxLines: 4, overflow: TextOverflow.ellipsis, style: context.bodyText.bodySmall),
        ],
      ),
    );
  }
}

class _ChartColors {
  const _ChartColors({
    required this.energy,
    required this.mood,
    required this.grid,
    required this.strip,
    required this.card,
    required this.note,
    required this.noteOwn,
    required this.line,
  });

  factory _ChartColors.of(AppPalette p) => _ChartColors(
    energy: p.brass,
    mood: p.mood,
    grid: p.lineStrong,
    strip: p.tone,
    card: p.card,
    note: p.tone,
    noteOwn: p.brass,
    line: p.brass.withValues(alpha: 0.45),
  );

  final Color energy, mood, grid, strip, card, note, noteOwn, line;
}

class _Geometry {
  _Geometry(this.day, this.entries, this.size) {
    final hours = chartHours(entries, day);
    startHour = hours.start;
    endHour = hours.end;
    plotLeft = _leftAxis;
    plotRight = math.max(plotLeft + 1, size.width - _rightPad);
    plotTop = _topPad;
    plotBottom = plotTop + _plotHeight;
    stripTop = plotBottom + _stripGap;
    stripBottom = stripTop + _stripHeight;
    markerTop = stripBottom + _markerGap;
    for (final entry in entries) {
      final x = xOf(entry.recordedAt);
      if (entry.hasValues) {
        hits.add(ChartHit(entry, Offset(x, yOf(entry.energy!)), _pointRadius));
      } else {
        hits.add(ChartHit(entry, Offset(x, markerTop + _markerSize / 2), _markerSize / 2));
      }
    }
    // A valued entry with a note also gets a marker under the strip.
    for (final entry in entries) {
      if (entry.hasValues && entry.hasNote) {
        markers.add(ChartHit(entry, Offset(xOf(entry.recordedAt), markerTop + _markerSize / 2), _markerSize / 2));
      } else if (!entry.hasValues) {
        markers.add(hits.firstWhere((h) => h.entry.id == entry.id));
      }
    }
  }

  final DateTime day;
  final List<EnergyEntry> entries;
  final Size size;
  late final int startHour, endHour;
  late final double plotLeft, plotRight, plotTop, plotBottom, stripTop, stripBottom, markerTop;
  final List<ChartHit> hits = [];
  final List<ChartHit> markers = [];

  double xOfHours(double hours) =>
      plotLeft + (plotRight - plotLeft) * ((hours - startHour) / (endHour - startHour)).clamp(0.0, 1.0);

  double xOf(DateTime t) => xOfHours(t.difference(DateTime(day.year, day.month, day.day)).inMinutes / 60);

  double yOf(int energy) => plotBottom - (plotBottom - plotTop) * energy / 100;
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.geometry,
    required this.meetings,
    required this.day,
    required this.selectedId,
    required this.colors,
    required this.labelStyle,
    required this.meetingColor,
    required this.semantics,
  });

  final List<CustomPainterSemantics> Function(Size size) semantics;
  final _Geometry geometry;
  final List<MeetingSpan> meetings;
  final DateTime day;
  final int? selectedId;
  final _ChartColors colors;
  final TextStyle labelStyle;
  final Color meetingColor;

  void _label(Canvas canvas, String text, Offset anchor, {TextAlign align = TextAlign.center}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout();
    final dx = switch (align) {
      TextAlign.right => anchor.dx - painter.width,
      TextAlign.left => anchor.dx,
      _ => anchor.dx - painter.width / 2,
    };
    painter.paint(canvas, Offset(dx, anchor.dy - painter.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final dayStart = DateTime(day.year, day.month, day.day);
    // Meetings first, so everything else is drawn above the bands.
    for (final meeting in meetings) {
      final from = g.xOfHours(meeting.start.difference(dayStart).inMinutes / 60);
      final to = g.xOfHours(meeting.end.difference(dayStart).inMinutes / 60);
      if (to <= from) continue;
      canvas.drawRRect(
        RRect.fromLTRBR(from, g.plotTop, to, g.stripBottom, const Radius.circular(Space.s4)),
        Paint()..color = meetingColor.withValues(alpha: 0.22),
      );
    }
    // Grid: 0, 50 and 100.
    for (final value in const [0, 50, 100]) {
      final y = g.yOf(value);
      final paint = Paint()
        ..color = colors.grid
        ..strokeWidth = Metrics.hairline;
      if (value == 0) {
        canvas.drawLine(Offset(g.plotLeft, y), Offset(g.plotRight, y), paint);
      } else {
        _dashed(canvas, Offset(g.plotLeft, y), Offset(g.plotRight, y), paint);
      }
      _label(canvas, '$value', Offset(g.plotLeft - Space.s8, y), align: TextAlign.right);
    }
    // Mood strip.
    canvas.drawRRect(
      RRect.fromLTRBR(g.plotLeft, g.stripTop, g.plotRight, g.stripBottom, const Radius.circular(Space.s8)),
      Paint()..color = colors.strip,
    );
    // Hour labels.
    for (var hour = g.startHour; hour <= g.endHour; hour++) {
      if (hour % 3 != 0) continue;
      _label(canvas, '${hour % 24}', Offset(g.xOfHours(hour.toDouble()), g.markerTop + _markerSize + Space.s12));
    }
    final valued = g.entries.where((e) => e.hasValues).toList()..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    // The faint dotted line only links the order of the points.
    for (var i = 1; i < valued.length; i++) {
      _dashed(
        canvas,
        Offset(g.xOf(valued[i - 1].recordedAt), g.yOf(valued[i - 1].energy!)),
        Offset(g.xOf(valued[i].recordedAt), g.yOf(valued[i].energy!)),
        Paint()
          ..color = colors.line
          ..strokeWidth = Metrics.focusBorder
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final entry in valued) {
      final x = g.xOf(entry.recordedAt);
      // Mood bar.
      final barHeight = (_stripHeight - Space.s8) * entry.mood! / 5;
      canvas.drawRRect(
        RRect.fromLTRBR(
          x - _moodBarWidth / 2,
          g.stripBottom - Space.s4 - barHeight,
          x + _moodBarWidth / 2,
          g.stripBottom - Space.s4,
          const Radius.circular(Space.s2),
        ),
        Paint()..color = colors.mood,
      );
    }
    for (final entry in valued) {
      final center = Offset(g.xOf(entry.recordedAt), g.yOf(entry.energy!));
      final selected = entry.id == selectedId;
      if (entry.kind == EntryKind.morning) {
        canvas.drawCircle(center, _pointRadius, Paint()..color = colors.card);
        canvas.drawCircle(
          center,
          _pointRadius - 1,
          Paint()
            ..color = colors.energy
            ..style = PaintingStyle.stroke
            ..strokeWidth = Metrics.focusBorder + 0.5,
        );
      } else {
        canvas.drawCircle(center, _pointRadius, Paint()..color = colors.energy);
      }
      if (selected) {
        canvas.drawCircle(
          center,
          _pointRadius + Space.s4,
          Paint()
            ..color = colors.energy.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = Metrics.focusBorder,
        );
      }
    }
    // Note markers under the strip: notes of the day in the accent colour.
    for (final marker in g.markers) {
      final own = !marker.entry.hasValues;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: marker.center, width: _markerSize, height: _markerSize),
          const Radius.circular(Space.s4),
        ),
        Paint()..color = own ? colors.noteOwn : colors.note,
      );
    }
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total == 0) return;
    final direction = (b - a) / total;
    var travelled = 0.0;
    while (travelled < total) {
      final end = math.min(travelled + Metrics.dashLength, total);
      canvas.drawLine(a + direction * travelled, a + direction * end, paint);
      travelled += Metrics.dashLength + Metrics.dashGap;
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.geometry != geometry ||
      old.selectedId != selectedId ||
      old.meetings != meetings ||
      old.colors != colors;

  @override
  SemanticsBuilderCallback? get semanticsBuilder => semantics;

  @override
  bool shouldRebuildSemantics(_ChartPainter old) => true;
}
