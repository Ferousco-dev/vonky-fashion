/// A size as people write it: 40, 40.5, never 40.0.
String size(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Reads a typed size. Accepts a comma for the decimal point.
/// Returns null when it is not a size between 0 and 1000.
double? readSize(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite || value < 0 || value > 1000) {
    return null;
  }
  return value;
}

String plural(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';

/// Money as people write it: ₦25,000.
String money(int naira) {
  final digits = naira.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return '${naira < 0 ? '-' : ''}₦$out';
}

/// Reads a typed amount, with or without commas. Null when it is not a
/// whole amount from 0 to a billion.
int? readMoney(String text) {
  final value = int.tryParse(text.replaceAll(RegExp(r'[,\s₦]'), ''));
  if (value == null || value < 0 || value > 1000000000) return null;
  return value;
}

/// Digits with commas, no sign: 25,000.
String grouped(int value) => money(value).substring(1);

/// The same length in another unit ('in' or 'cm'), to two decimals: 40 in
/// is 101.6 cm, and 101.6 cm is 40 in again.
double toUnit(double value, String from, String to) {
  if (from == to) return value;
  final moved = to == 'cm' ? value * 2.54 : value / 2.54;
  return (moved * 100).round() / 100;
}
