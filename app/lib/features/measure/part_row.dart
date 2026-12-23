import '../../core/brand/radii.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/brand/colors.dart';
import 'parts.dart';

/// One part on the form: its name and a box for the size.
class PartRow extends StatelessWidget {
  const PartRow({
    super.key,
    required this.part,
    required this.controller,
    required this.unit,
    required this.wrong,
    required this.onChanged,
  });

  final String part;
  final TextEditingController controller;
  final String unit;

  /// The typed size could not be read.
  final bool wrong;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 7, 12, 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            partLabel(part),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, color: VonkyColors.ink),
          ),
        ),
        SizedBox(
          width: 116,
          child: CupertinoTextField(
            controller: controller,
            placeholder: '0',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              LengthLimitingTextInputFormatter(7),
            ],
            textAlign: TextAlign.right,
            onChanged: (_) => onChanged(),
            cursorColor: VonkyColors.ink,
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                unit,
                style: TextStyle(fontSize: 14, color: VonkyColors.muted),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(10, 9, 6, 9),
            placeholderStyle: TextStyle(
              fontFamily: 'Satoshi',
              fontSize: 16,
              color: VonkyColors.hint,
            ),
            style: TextStyle(
              fontFamily: 'Satoshi',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VonkyColors.ink,
            ),
            decoration: BoxDecoration(
              color: VonkyColors.soft,
              borderRadius: BorderRadius.circular(Radii.small),
              border: wrong ? Border.all(color: VonkyColors.danger) : null,
            ),
          ),
        ),
      ],
    ),
  );
}
