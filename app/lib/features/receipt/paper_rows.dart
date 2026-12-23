import 'package:flutter/widgets.dart';

import '../../core/format/numbers.dart';
import 'paper_text.dart';

/// Printed words that are not typed in, like "Subtotal".
Widget paperLabel(String text, {double size = 16, bool bold = false}) => Text(
  text,
  style: paperStyle(size: size, bold: bold),
);

/// A sum the receipt works out itself.
Widget paperSum(int value, {double size = 16, bool bold = false}) => Text(
  grouped(value),
  textAlign: TextAlign.right,
  style: paperStyle(size: size, bold: bold),
);

/// A name on the left and an amount in naira on the right.
Widget paperRow(
  Widget left,
  Widget amount, {
  double size = 16,
  bool bold = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
  child: Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: 12),
      Text(
        '\u20A6',
        style: paperStyle(size: size, bold: bold),
      ),
      SizedBox(width: bold ? 130 : 96, child: amount),
    ],
  ),
);
