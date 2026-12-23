import '../../core/format/numbers.dart';
import 'parts.dart';

final _pair = RegExp(r'([A-Za-z][A-Za-z ]*?)\s*[:=\-]?\s*(\d+(?:[.,]\d+)?)');

/// Turns notes typed in one go into parts and sizes:
/// "chest 40, waist 34.5 hips: 38" gives chest 40, waist 34.5, hip 38.
/// Anything it cannot read is left out.
Map<String, double> readNotes(String notes) {
  final found = <String, double>{};
  // A comma between two digits is a decimal point, not a break.
  for (final chunk in notes.split(RegExp(r'(?<!\d),|,(?!\d)|[;\n]'))) {
    for (final match in _pair.allMatches(chunk)) {
      final part = partKey(match[1]!);
      final value = readSize(match[2]!);
      if (part.isEmpty || part.length > 60 || value == null) continue;
      found[part] = value;
    }
  }
  return found;
}
