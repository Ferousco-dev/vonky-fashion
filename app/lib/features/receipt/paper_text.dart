import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/brand/colors.dart';
import '../../core/format/money_input.dart';

/// Receipt print: even-width letters, as a till prints them.
TextStyle paperStyle({double size = 16, bool bold = false}) => TextStyle(
  fontFamily: 'Menlo',
  fontFamilyFallback: const ['Courier', 'monospace'],
  fontSize: size,
  height: 1.25,
  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
  color: VonkyColors.paperInk,
);

/// A piece of the receipt you can tap and retype. It has no box, so it
/// reads as print.
class PaperText extends StatelessWidget {
  const PaperText(
    this.controller, {
    super.key,
    this.size = 16,
    this.bold = false,
    this.align = TextAlign.left,
    this.money = false,
    this.hint,
    this.locked = false,
  });

  final TextEditingController controller;
  final double size;
  final bool bold;
  final TextAlign align;

  /// Digits only, with commas.
  final bool money;
  final String? hint;

  /// A kept receipt: it reads the same but cannot be typed in.
  final bool locked;

  @override
  Widget build(BuildContext context) => CupertinoTextField(
    controller: controller,
    readOnly: locked,
    enableInteractiveSelection: !locked,
    decoration: null,
    padding: EdgeInsets.zero,
    style: paperStyle(size: size, bold: bold),
    placeholder: locked ? null : hint,
    placeholderStyle: paperStyle(
      size: size,
      bold: bold,
    ).copyWith(color: VonkyColors.paperShadow),
    textAlign: align,
    cursorColor: VonkyColors.paperInk,
    keyboardType: money ? TextInputType.number : TextInputType.text,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [
      if (money) const MoneyInput() else LengthLimitingTextInputFormatter(40),
    ],
  );
}
