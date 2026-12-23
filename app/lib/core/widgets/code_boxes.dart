import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../brand/colors.dart';
import '../brand/radii.dart';

/// A short code typed into boxes, one per character, in groups.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({
    super.key,
    required this.controller,
    required this.length,
    required this.label,
    this.digits = false,
    this.autofocus = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final int length;
  final String label;

  /// Numbers only. Otherwise letters and numbers, shown in capitals.
  final bool digits;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Widget _box(int i, String text) {
    final here =
        _focus.hasFocus && i == text.length.clamp(0, widget.length - 1);
    return Container(
      width: 38,
      height: 50,
      margin: EdgeInsets.only(
        right: i == widget.length - 1
            ? 0
            : (i + 1) * 2 == widget.length
            ? 16
            : 6,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VonkyColors.white,
        borderRadius: BorderRadius.circular(Radii.small),
        border: Border.all(
          color: here ? VonkyColors.ink : VonkyColors.line,
          width: here ? 1.6 : 1,
        ),
      ),
      child: Text(
        i < text.length ? text[i] : '',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: VonkyColors.ink,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    textField: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focus.requestFocus,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The real box that takes the typing. It is there but not seen.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                autocorrect: false,
                enableSuggestions: false,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: widget.digits
                    ? TextInputType.number
                    : TextInputType.visiblePassword,
                textCapitalization: TextCapitalization.characters,
                autofillHints: widget.digits
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                inputFormatters: [
                  TextInputFormatter.withFunction((before, after) {
                    final kept = after.text.toUpperCase().replaceAll(
                      RegExp(widget.digits ? r'[^0-9]' : r'[^A-Z0-9]'),
                      '',
                    );
                    final cut = kept.length > widget.length
                        ? kept.substring(0, widget.length)
                        : kept;
                    return TextEditingValue(
                      text: cut,
                      selection: TextSelection.collapsed(offset: cut.length),
                    );
                  }),
                ],
                onChanged: (text) {
                  setState(() {});
                  widget.onChanged?.call(text);
                },
              ),
            ),
          ),
          IgnorePointer(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.length; i++)
                    _box(i, widget.controller.text),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
