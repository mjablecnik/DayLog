import 'package:daylog/core/ui_preferences.dart';
import 'package:daylog/shell/module_launcher.dart';
import 'package:daylog/shell/destination.dart';
import 'package:daylog/shell/module.dart';
import 'package:daylog/shell/module_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_kit/common/_harness.dart';

void main() {
  testWidgets('shows the active module pages and moves the module button', (
    tester,
  ) async {
    for (final side in ModuleButtonSide.values) {
      Destination? selected;
      await pumpCommon(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: ModuleBar(
            location: ShellLocation.at(Destination.history),
            side: side,
            hasPrevious: false,
            onSelectPage: (page) => selected = page,
            onOpenLauncher: () {},
            onPreviousModule: () {},
          ),
        ),
      );
      final button = tester.getCenter(find.byKey(moduleButtonKey));
      final timer = find.byKey(moduleBarTabKey(Destination.timer));
      final timerCenter = tester.getCenter(timer);
      expect(button.dx < timerCenter.dx, side == ModuleButtonSide.left);
      expect(find.byKey(moduleBarTabKey(Destination.missions)), findsNothing);
      await tester.tap(timer);
      expect(selected, Destination.timer);
    }
  });

  testWidgets('switches to the previous module once per swipe', (tester) async {
    var swipes = 0;
    var taps = 0;
    await pumpCommon(
      tester,
      Center(
        child: ModuleButton(
          module: Module.time,
          onTap: () => taps++,
          onSwipe: () => swipes++,
          hasPrevious: true,
        ),
      ),
    );

    final button = find.byType(ModuleButton);
    await tester.drag(button, const Offset(96, 0));
    expect(swipes, 1);
    expect(taps, 0);
    await tester.tap(button);
    expect(taps, 1);
  });

  testWidgets('the Office module bar has two tabs and switches pages', (tester) async {
    Destination? selected;
    await pumpCommon(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: ModuleBar(
          location: ShellLocation.at(Destination.calendar),
          side: ModuleButtonSide.left,
          hasPrevious: false,
          onSelectPage: (page) => selected = page,
          onOpenLauncher: () {},
          onPreviousModule: () {},
        ),
      ),
    );
    expect(find.byKey(moduleBarTabKey(Destination.calendar)), findsOneWidget);
    expect(find.byKey(moduleBarTabKey(Destination.notes)), findsOneWidget);
    expect(find.byKey(moduleBarTabKey(Destination.timer)), findsNothing);
    await tester.tap(find.byKey(moduleBarTabKey(Destination.notes)));
    expect(selected, Destination.notes);
  });

  test('launcherRows puts a single trailing module in its own row', () {
    expect(launcherRows(Module.launchable.take(3).toList()).map((r) => r.length), [2, 1]);
    expect(launcherRows(Module.launchable).map((r) => r.length), [2, 2]);
    expect(launcherRows(const [Module.time]).map((r) => r.length), [1]);
    expect(launcherRows(const []), isEmpty);
  });
}
