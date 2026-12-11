import 'package:daylog/energy/data/energy_models.dart';
import 'package:daylog/energy/domain/energy_csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' hide expect, group, test, setUp, tearDown, isNull;

import '../helpers.dart';

/// A minimal RFC 4180 parser for the round trip.
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(field.toString());
      field.clear();
    } else if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') {
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
      i++;
    } else {
      field.write(c);
    }
  }
  return rows;
}

void main() {
  const alphabet = ['a', 'B', ',', '"', '\n', '\r\n', ' ', 'é', ';', '😀'];
  final anyText = any.list(any.choose(alphabet)).map((parts) => parts.join());

  // Feature: energy-module, Property 6: CSV round trip
  Glados2(any.list(anyText), any.intInRange(0, 1000)).test('notes with commas, quotes and line breaks survive', (notes, seed) {
    final entries = [
      for (var i = 0; i < notes.length; i++)
        fakeEntry(
          id: i + 1,
          kind: i.isEven ? EntryKind.check : EntryKind.note,
          at: DateTime(2026, 12, 11, 4).add(Duration(minutes: (seed + i * 7) % 900)),
          energy: (seed + i) % 101,
          mood: 1 + (seed + i) % 5,
          note: notes[i].trim().isEmpty ? null : notes[i].trim(),
          tags: {if (i % 3 == 0) 'coffee', if (i % 3 == 1) 'meeting'},
        ),
    ];
    final rows = parseCsv(buildEnergyCsv(entries));
    expect(rows.first, energyCsvColumns);
    expect(rows.length, entries.length + 1);
    final sorted = [...entries]..sort((a, b) {
      final t = a.recordedAt.compareTo(b.recordedAt);
      return t != 0 ? t : a.id.compareTo(b.id);
    });
    for (var i = 0; i < sorted.length; i++) {
      final row = rows[i + 1];
      final e = sorted[i];
      expect(row[0], isoWithOffset(e.recordedAt, e.utcOffsetMinutes));
      expect(row[2], e.kind.name);
      expect(row[3], e.energy?.toString() ?? '');
      expect(row[6], e.note ?? '');
      expect(row[7], (e.tagKeys.toList()..sort()).join(';'));
    }
  });

  test('a morning entry carries its sleep and the day', () {
    final entry = fakeEntry(
      kind: EntryKind.morning,
      at: DateTime(2026, 12, 11, 7, 5),
      energy: 70,
      mood: 4,
      focus: 65,
      sleep: SleepRecord(
        id: 1,
        sleepStart: DateTime(2026, 12, 10, 23, 40),
        wakeTime: DateTime(2026, 12, 11, 7, 5),
        quality: 4,
        nightWakeups: 1,
      ),
    );
    final row = parseCsv(buildEnergyCsv([entry]))[1];
    expect(row[1], '2026-12-11');
    expect(row[2], 'morning');
    expect(row[5], '65');
    expect(row[10], '445');
    expect(row[11], '4');
    expect(row[12], '1');
  });

  test('the offset is written with a sign and two digits', () {
    final text = isoWithOffset(DateTime(2026, 12, 11, 14, 45), 60);
    expect(text, '2026-12-11T14:45:00+01:00');
    expect(isoWithOffset(DateTime(2026, 12, 11, 14, 45), -330), '2026-12-11T14:45:00-05:30');
  });
}
