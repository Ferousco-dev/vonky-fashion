import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/format/numbers.dart';
import 'package:vonky_measure/core/format/when.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/features/piece/diff.dart';
import 'package:vonky_measure/features/measure/quick_entry.dart';

Version v(Map<String, double> values, {String unit = 'in'}) => Version(
  id: 'x',
  garmentId: 'g',
  unit: unit,
  values: values,
  deviceId: 'd',
  createdAt: DateTime(2026),
);

void main() {
  test('reads notes typed in one go', () {
    expect(readNotes('chest 40, waist 34.5 hips: 38'), {
      'chest': 40.0,
      'waist': 34.5,
      'hip': 38.0,
    });
    expect(readNotes('Top length 28\nround sleeve=14,5'), {
      'top length': 28.0,
      'round sleeve': 14.5,
    });
    expect(readNotes('Chest 40 Waist 34'), {'chest': 40.0, 'waist': 34.0});
    expect(readNotes('call her on friday'), isEmpty);
    expect(readNotes('chest 4000'), isEmpty);
  });

  test('sizes read and print the way people write them', () {
    expect(size(40), '40');
    expect(size(40.5), '40.5');
    expect(size(40.25), '40.25');
    expect(readSize('40,5'), 40.5);
    expect(readSize('-1'), isNull);
    expect(readSize('wide'), isNull);
    expect(readSize('1001'), isNull);
  });

  test('says what a new version changed', () {
    final first = v({'chest': 40, 'waist': 34, 'knee': 16});
    final next = v({'chest': 41, 'waist': 34, 'hip': 38});
    expect(whatChanged(first, null), '3 parts');
    expect(whatChanged(next, first), 'Chest 40 to 41, Hip added, Knee removed');
    expect(whatChanged(first, first), 'No changes');
  });

  test('times read plainly', () {
    final now = DateTime(2026, 12, 23, 15);
    expect(when(DateTime(2026, 12, 23, 9, 5), now: now), 'Today 09:05');
    expect(when(DateTime(2026, 12, 22, 23, 59), now: now), 'Yesterday 23:59');
    expect(when(DateTime(2026, 12, 12), now: now), '12 Dec');
    expect(when(DateTime(2025, 12, 12), now: now), '12 Dec 2025');
  });
}
