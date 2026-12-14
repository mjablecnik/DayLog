import 'dart:ui' show Tristate;
import 'package:daylog/ui_kit/controls/scale_picker.dart';
import 'package:daylog/ui_kit/controls/value_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../common/_harness.dart';

void main() {
  Widget slider({
    required int? value,
    required ValueChanged<int?> onChanged,
    int? ghost,
    bool optional = false,
  }) => Padding(
    padding: const EdgeInsets.all(20),
    child: ValueSlider(
      value: value,
      onChanged: onChanged,
      ghost: ghost,
      label: 'Energy',
      minLabel: '0 · none',
      maxLabel: '100 · full',
      hint: ghost == null ? null : 'last $ghost %',
      optional: optional,
      optionalText: 'optional',
      unsetText: 'not set',
    ),
  );

  testWidgets('shows the value in percent, the hint and both scale labels', (tester) async {
    await pumpCommon(tester, slider(value: 58, onChanged: (_) {}, ghost: 66));
    expect(find.text('58 %'), findsOneWidget);
    expect(find.text('last 66 %'), findsOneWidget);
    expect(find.text('0 · none'), findsOneWidget);
    expect(find.text('100 · full'), findsOneWidget);
  });

  testWidgets('a drag and a touch change the value along the track', (tester) async {
    int? value = 10;
    await pumpCommon(tester, StatefulBuilder(builder: (context, setState) => slider(value: value, onChanged: (v) => setState(() => value = v))));
    final track = tester.getRect(find.byType(CustomPaint).last);
    await tester.tapAt(Offset(track.left + track.width * 0.5, track.center.dy));
    expect(value, 50);
    await tester.dragFrom(Offset(track.left + track.width * 0.5, track.center.dy), Offset(track.width * 0.3, 0));
    expect(value, 80);
    await tester.tapAt(Offset(track.right + 100, track.center.dy));
    await tester.tapAt(Offset(track.left + 1, track.center.dy));
    expect(value, 0);
  });

  test('a touch snaps to the nearest multiple of 5', () {
    expect(ValueSlider.valueAt(0, 200), 0);
    expect(ValueSlider.valueAt(101, 200), 50); // 50.5 %
    expect(ValueSlider.valueAt(107, 200), 55); // 53.5 %
    expect(ValueSlider.valueAt(104, 200), 50); // 52 %
    expect(ValueSlider.valueAt(300, 200), 100);
    expect(ValueSlider.valueAt(-20, 200), 0);
  });

  for (final (direction, expected) in [('increase', 70), ('decrease', 65)]) {
    testWidgets('a value off the grid steps onto it ($direction)', (tester) async {
      final handle = tester.ensureSemantics();
      int? value = 66;
      await pumpCommon(tester, StatefulBuilder(builder: (context, setState) => slider(value: value, onChanged: (v) => setState(() => value = v))));
      final energy = find.semantics.byLabel('Energy');
      direction == 'increase' ? tester.semantics.increase(energy) : tester.semantics.decrease(energy);
      await tester.pump();
      expect(value, expected);
      handle.dispose();
    });
  }

  testWidgets('semantics expose the percent and step by 5', (tester) async {
    final handle = tester.ensureSemantics();
    int? value = 50;
    await pumpCommon(tester, StatefulBuilder(builder: (context, setState) => slider(value: value, onChanged: (v) => setState(() => value = v))));
    final energy = find.semantics.byLabel('Energy');
    SemanticsNode node() => tester.getSemantics(find.bySemanticsLabel('Energy'));
    expect(node().value, '50 %');
    tester.semantics.increase(energy);
    await tester.pump();
    expect(value, 55);
    tester.semantics.decrease(energy);
    await tester.pump();
    tester.semantics.decrease(energy);
    await tester.pump();
    expect(value, 45);
    expect(node().getSemanticsData().hasAction(SemanticsAction.increase), isTrue);
    handle.dispose();
  });

  testWidgets('an optional slider shows an empty track, is set by a touch and cleared by the button', (tester) async {
    int? value;
    await pumpCommon(tester, StatefulBuilder(builder: (context, setState) => slider(value: value, optional: true, onChanged: (v) => setState(() => value = v))));
    expect(find.text('not set'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('value-slider-clear')), findsNothing);
    final track = tester.getRect(find.byType(CustomPaint).last);
    await tester.tapAt(Offset(track.left + track.width * 0.25, track.center.dy));
    expect(value, 25);
    await tester.pump();
    final clear = find.byKey(const ValueKey<String>('value-slider-clear'));
    expect(clear, findsOneWidget);
    expect(tester.getSize(clear).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(clear).height, greaterThanOrEqualTo(44));
    await tester.tap(clear);
    expect(value, isNull);
    await tester.pump();
    expect(find.text('not set'), findsOneWidget);
  });

  testWidgets('a non-optional slider has no clear button', (tester) async {
    await pumpCommon(tester, slider(value: 40, onChanged: (_) {}));
    expect(find.byKey(const ValueKey<String>('value-slider-clear')), findsNothing);
  });

  group('ScalePicker', () {
    testWidgets('selects an option, with 44 px targets and labels under it', (tester) async {
      int value = 3;
      await pumpCommon(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(20),
            child: ScalePicker(value: value, onChanged: (v) => setState(() => value = v), minLabel: '1 · bad', maxLabel: '5 · great', tone: ScaleTone.mood),
          ),
        ),
      );
      for (var n = 1; n <= 5; n++) {
        expect(tester.getSize(find.byKey(ValueKey<String>('scale-option-$n'))).height, greaterThanOrEqualTo(44));
        expect(tester.getSize(find.byKey(ValueKey<String>('scale-option-$n'))).width, greaterThanOrEqualTo(44));
      }
      expect(find.text('1 · bad'), findsOneWidget);
      expect(find.text('5 · great'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('scale-option-4')));
      expect(value, 4);
    });

    testWidgets('exposes each option as a selectable button, the ends with their label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCommon(tester, ScalePicker(value: 2, onChanged: (_) {}, minLabel: 'bad', maxLabel: 'great'));
      expect(tester.getSemantics(find.bySemanticsLabel('1 bad')).flagsCollection.isButton, isTrue);
      expect(tester.getSemantics(find.bySemanticsLabel('5 great')).flagsCollection.isButton, isTrue);
      expect(tester.getSemantics(find.bySemanticsLabel('2')).flagsCollection.isSelected, Tristate.isTrue);
      expect(find.bySemanticsLabel('3'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('can hide its labels', (tester) async {
      await pumpCommon(tester, ScalePicker(value: 2, onChanged: (_) {}, minLabel: 'bad', maxLabel: 'great', showLabels: false));
      expect(find.text('bad'), findsNothing);
    });
  });
}
