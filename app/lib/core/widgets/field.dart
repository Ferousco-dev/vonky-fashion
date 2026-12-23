import '../brand/radii.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../brand/colors.dart';

/// Put above fields to give them the desktop sign-in look: no label
/// above, the label inside as the placeholder, on a soft grey box.
class LabelInside extends InheritedWidget {
  const LabelInside({super.key, required super.child});

  @override
  bool updateShouldNotify(LabelInside old) => false;
}

/// Soft grey text box with a label above it.
class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard,
    this.lines = 1,
    this.error,
    this.autofocus = false,
    this.secret = false,
    this.fill,
    this.formatters,
    this.limit,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final int lines;

  /// Shown under the box in red when set.
  final String? error;
  final bool autofocus;

  /// Hides what is typed, for passwords.
  final bool secret;

  /// What the keyboard may offer to fill in, such as a saved email.
  final List<String>? fill;
  final List<TextInputFormatter>? formatters;

  /// The most characters the box takes.
  final int? limit;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final inside =
        context.dependOnInheritedWidgetOfExactType<LabelInside>() != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!inside) ...[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: VonkyColors.ink,
            ),
          ),
          const SizedBox(height: 6),
        ],
        CupertinoTextField(
          controller: controller,
          placeholder: inside ? label : hint,
          placeholderStyle: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 16,
            color: VonkyColors.hint,
          ),
          keyboardType: keyboard,
          inputFormatters: formatters,
          maxLength: limit,
          autofocus: autofocus,
          obscureText: secret,
          autofillHints: fill,
          enableSuggestions: !secret,
          autocorrect: false,
          minLines: lines,
          maxLines: lines,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          cursorColor: VonkyColors.ink,
          scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: VonkyColors.ink,
          ),
          decoration: BoxDecoration(
            color: inside ? VonkyColors.group : VonkyColors.white,
            borderRadius: BorderRadius.circular(inside ? 12 : Radii.field),
            border: error == null
                ? null
                : Border.all(color: VonkyColors.danger),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error!,
              style: TextStyle(fontSize: 13.5, color: VonkyColors.danger),
            ),
          ),
      ],
    );
  }
}
