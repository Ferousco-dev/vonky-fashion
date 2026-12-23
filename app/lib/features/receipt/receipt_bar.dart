import 'package:flutter/cupertino.dart';

import '../../core/brand/colors.dart';
import '../../core/widgets/round_button.dart';
import 'receipt_paper.dart';

/// The top of the receipt screen: X at the left; share and print at the
/// right; and under them the slot the paper comes out of.
class ReceiptBar extends StatelessWidget {
  const ReceiptBar({
    super.key,
    required this.onClose,
    this.onEarlier,
    required this.onShare,
    required this.onPrint,
  });

  final VoidCallback onClose;

  /// Opens earlier versions. Null when there are none to show.
  final VoidCallback? onEarlier;

  final VoidCallback onShare;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            RoundButton(
              icon: CupertinoIcons.xmark,
              label: 'Close',
              onPressed: onClose,
            ),
            const Spacer(),
            if (onEarlier != null) ...[
              RoundButton(
                icon: CupertinoIcons.clock,
                label: 'Earlier versions',
                onPressed: onEarlier,
              ),
              const SizedBox(width: 10),
            ],
            RoundButton(
              icon: CupertinoIcons.share,
              label: 'Share',
              onPressed: onShare,
            ),
            const SizedBox(width: 10),
            RoundButton(
              icon: CupertinoIcons.printer,
              label: 'Print',
              filled: true,
              onPressed: onPrint,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        width: ReceiptPaper.width + 28,
        height: 8,
        decoration: ShapeDecoration(
          color: VonkyColors.ink,
          shape: const StadiumBorder(),
        ),
      ),
    ],
  );
}
