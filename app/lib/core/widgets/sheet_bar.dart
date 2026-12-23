import 'package:flutter/cupertino.dart';

import '../brand/colors.dart';
import 'round_button.dart';

/// The top of an Apple sheet: close on the left, the title, done on the right.
class SheetBar extends StatelessWidget {
  const SheetBar({
    super.key,
    required this.title,
    required this.onClose,
    this.onDone,
    this.tick = true,
  });

  final String title;
  final VoidCallback onClose;

  /// Null while the sheet is not ready to be saved.
  final VoidCallback? onDone;

  /// False for a sheet with nothing to save: no tick is drawn.
  final bool tick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
    child: Row(
      children: [
        RoundButton(
          icon: CupertinoIcons.xmark,
          label: 'Close',
          onPressed: onClose,
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VonkyColors.ink,
            ),
          ),
        ),
        if (!tick)
          const SizedBox(width: 44)
        else
          RoundButton(
            icon: CupertinoIcons.checkmark_alt,
            label: 'Done',
            filled: true,
            onPressed: onDone,
          ),
      ],
    ),
  );
}
