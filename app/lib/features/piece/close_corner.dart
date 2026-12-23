import 'package:flutter/cupertino.dart';

import '../../core/widgets/round_button.dart';

/// The buttons along the top of an opened cloth: X at the left, and the
/// receipt at the right on the same line. They fade as the cloth is
/// pulled away.
class TopCorners extends StatelessWidget {
  const TopCorners({
    super.key,
    required this.showing,
    required this.away,
    required this.onClose,
    required this.onReceipt,
  });

  final Animation<double> showing;
  final double away;
  final VoidCallback onClose;

  /// Null when the person may not make receipts: the button is left out.
  final VoidCallback? onReceipt;

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + 8,
    left: 12,
    right: 12,
    child: FadeTransition(
      opacity: showing,
      child: Opacity(
        opacity: 1 - away,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RoundButton(
              icon: CupertinoIcons.xmark,
              label: 'Close',
              onPressed: onClose,
            ),
            if (onReceipt != null)
              RoundButton(
                icon: CupertinoIcons.doc_text,
                label: 'Receipt',
                onPressed: onReceipt,
              ),
          ],
        ),
      ),
    ),
  );
}
