import 'package:flutter/services.dart';

import 'numbers.dart';

/// Keeps a money box to digits and adds the commas as you type.
class MoneyInput extends TextInputFormatter {
  const MoneyInput();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > 10) return oldValue;
    final text = grouped(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
