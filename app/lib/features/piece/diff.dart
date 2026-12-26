import '../../core/format/numbers.dart';
import '../../data/models.dart';
import '../measure/parts.dart';

/// What a saved set changed compared with the one it started from,
/// e.g. "Chest 40 to 41, Hip added".
String whatChanged(Version version, Version? parent) {
  if (parent == null) {
    return plural(version.values.length, 'part', 'parts');
  }
  final notes = <String>[];
  version.values.forEach((part, value) {
    final old = parent.values[part];
    // Compared as lengths: 40 in and 101.6 cm are no change.
    final before = old == null ? null : toUnit(old, parent.unit, version.unit);
    if (before == null) {
      notes.add('${partLabel(part)} added');
    } else if ((before - value).abs() > 0.005) {
      notes.add('${partLabel(part)} ${size(before)} to ${size(value)}');
    }
  });
  for (final part in parent.values.keys) {
    if (!version.values.containsKey(part)) {
      notes.add('${partLabel(part)} removed');
    }
  }
  if (version.unit != parent.unit) {
    notes.add('now in ${unitName(version.unit)}');
  }
  return notes.isEmpty ? 'No changes' : notes.join(', ');
}

String unitName(String unit) => unit == 'cm' ? 'centimetres' : 'inches';
