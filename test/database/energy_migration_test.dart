import 'dart:io';

import 'package:daylog/database/app_database.dart';
import 'dart:convert';

import 'package:daylog/database/export/database_export.dart';
import 'package:daylog/database/import/database_importer.dart';
import 'package:daylog/database/import/export_file.dart';
import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/services/energy_service.dart';
import 'package:daylog/core/clock.dart';
import 'package:daylog/quests/domain/xp_rules.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening a version 1 database adds the energy tables and keeps the data', () async {
    final directory = await Directory.systemTemp.createTemp('daylog_migration');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/db.sqlite');

    var db = AppDatabase.forTesting(NativeDatabase(file));
    await db.into(db.missions).insert(
      MissionsCompanion.insert(name: 'Kept', bonus: MissionBonus.small, createdAt: DateTime(2026, 12, 1)),
    );
    // Turn the fresh database into a version 1 one.
    for (final table in ['energy_entry_tags', 'energy_entries', 'energy_sleeps', 'energy_settings']) {
      await db.customStatement('DROP TABLE $table');
    }
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.missions).get()).single.name, 'Kept');
    expect(await db.select(db.energyEntries).get(), isEmpty);
    expect(await db.select(db.energySleeps).get(), isEmpty);
    final settings = await db.select(db.energySettingsTable).get();
    expect(settings.single.id, 1);
    expect(settings.single.intervalMinutes, 60);
    expect(settings.single.windowStartMinutes, 480);
    expect(settings.single.windowEndMinutes, 1260);
    expect(settings.single.remindersEnabled, isTrue);
    expect(settings.single.respectMeetings, isTrue);
  });

  test('the backup export includes the energy tables', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final service = EnergyService(db, _Clock());
    await service.create(
      EntryDraft(kind: EntryKind.check, recordedAt: DateTime(2026, 12, 11, 10), energy: 50, mood: 3, tagKeys: const {'tea'}),
    );
    final export = await exportDatabase(db, appName: 'DayLog', appVersion: '1', exportedAt: DateTime(2026, 12, 11));
    final tables = export['tables']! as Map<String, Object?>;
    expect(tables.keys, containsAll(['energy_entries', 'energy_entry_tags', 'energy_sleeps', 'energy_settings']));
    expect((tables['energy_entries']! as List), hasLength(1));
    expect((tables['energy_entry_tags']! as List), hasLength(1));
    expect((tables['energy_settings']! as List), hasLength(1));
  });

  test('importing an export without energy tables leaves the energy tables empty with default settings', () async {
    final source = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(source.close);
    final export = await exportDatabase(source, appName: 'DayLog', appVersion: '1', exportedAt: DateTime(2026, 12, 11));
    final tables = Map<String, Object?>.of(export['tables']! as Map<String, Object?>)
      ..removeWhere((name, _) => name.startsWith('energy_'));
    final old = ExportFile.parse(jsonEncode({...export, 'tables': tables, 'rowCounts': <String, int>{}}));
    final target = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(target.close);
    await DatabaseImporter(target, ImportHooks.none).import(old);
    expect(await target.select(target.energyEntries).get(), isEmpty);
    expect((await target.select(target.energySettingsTable).getSingle()).intervalMinutes, 60);
  });

  test('a backup with energy rows restores them and reschedules the reminders', () async {
    final source = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(source.close);
    final service = EnergyService(source, _Clock());
    await service.create(
      EntryDraft(kind: EntryKind.check, recordedAt: DateTime(2026, 12, 11, 10), energy: 50, mood: 3, tagKeys: const {'tea'}),
    );
    await service.updateSettings(EnergySettings.defaults.copyWith(intervalMinutes: 90));
    final export = await exportDatabase(source, appName: 'DayLog', appVersion: '1', exportedAt: DateTime(2026, 12, 11));
    final target = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(target.close);
    var rescheduled = 0;
    await DatabaseImporter(
      target,
      ImportHooks(writePreferences: (_) async => 0, afterImport: () async => rescheduled++),
    ).import(ExportFile.parse(jsonEncode(export)));
    final restored = EnergyService(target, _Clock());
    expect((await restored.allEntries()).single.tagKeys, {'tea'});
    expect((await restored.settings()).intervalMinutes, 90);
    expect(rescheduled, 1);
  });
}

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 11, 12);
}
