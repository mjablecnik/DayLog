import 'package:daylog/core/clock_provider.dart';
import 'package:daylog/database/app_database.dart';
import 'package:daylog/database/providers.dart';
import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_service.dart';
import 'package:daylog/energy/services/energy_providers.dart';
import 'package:daylog/l10n/app_localizations.dart';
import 'package:daylog/theme/app_theme.dart';
import 'package:daylog/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixed_clock.dart';
import '../../helpers/test_database.dart';
import '../helpers.dart';

/// An in-memory database, a fixed clock and a themed English app around a widget.
class EnergyHarness {
  EnergyHarness({DateTime? now, this.palette = AppPalette.guildBoard})
    : clock = FixedClock(now ?? DateTime(2026, 12, 11, 18, 2));

  final FixedClock clock;
  final AppPalette palette;
  late final AppDatabase db = createTestDatabase();
  late final EnergyService service = EnergyService(db, clock);
  final FakeNotificationPlugin plugin = FakeNotificationPlugin();
  List<Override> extraOverrides = const [];

  /// Pumps [child] on a phone-sized screen (390 x 844).
  Future<void> pump(WidgetTester tester, Widget child, {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          energyNotificationPluginProvider.overrideWithValue(plugin),
          energyL10nLoaderProvider.overrideWithValue(() async => lookupAppLocalizations(locale)),
          ...extraOverrides,
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(palette: palette),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await settle(tester);
  }

  /// Drift streams run on real async: give them time, then rebuild.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Runs [action] on real async, then lets the UI follow.
  Future<T> run<T>(WidgetTester tester, Future<T> Function() action) async {
    final result = (await tester.runAsync(action)) as T;
    await settle(tester);
    return result;
  }

  Future<EnergyEntry> check(WidgetTester tester, DateTime at, {int energy = 66, int mood = 4, int? focus = 60, String? note, Set<String> tags = const {}}) =>
      run(
        tester,
        () => service.create(
          EntryDraft(kind: EntryKind.check, recordedAt: at, energy: energy, mood: mood, focus: focus, note: note, tagKeys: tags),
        ),
      );

  /// Disposes the tree (the periodic timer must stop) and closes the database.
  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(() => db.close());
  }
}

/// Like [testWidgets] with an [EnergyHarness] that is disposed at the end.
void energyTest(
  String description,
  Future<void> Function(WidgetTester tester, EnergyHarness h) body, {
  DateTime? now,
  AppPalette palette = AppPalette.guildBoard,
}) {
  testWidgets(description, (tester) async {
    final h = EnergyHarness(now: now, palette: palette);
    try {
      await body(tester, h);
    } finally {
      await h.dispose(tester);
    }
  });
}
