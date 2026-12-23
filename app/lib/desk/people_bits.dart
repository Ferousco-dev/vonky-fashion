import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../core/brand/colors.dart';
import 'hover.dart';

/// A tick box in a table. A locked one is faded and cannot be clicked.
class TickBox extends StatelessWidget {
  const TickBox({
    super.key,
    required this.on,
    required this.locked,
    required this.label,
    required this.onTap,
  });

  final bool on;
  final bool locked;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: on ? VonkyColors.ink : null,
        borderRadius: BorderRadius.circular(6),
        border: on ? null : Border.all(color: VonkyColors.hint, width: 1.5),
      ),
      child: on
          ? HugeIcon(
              icon: HugeIcons.strokeRoundedTick02,
              size: 15,
              strokeWidth: 2.5,
              color: VonkyColors.white,
            )
          : null,
    );
    if (locked) return Opacity(opacity: 0.35, child: box);
    return Semantics(
      checked: on,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(8), child: box),
        ),
      ),
    );
  }
}

/// A small button at the end of a table row.
Widget tableButton(String label, VoidCallback onTap, {bool strong = false}) =>
    Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Hover(
        onTap: onTap,
        radius: 10,
        chosen: strong,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: strong ? VonkyColors.ink : VonkyColors.danger,
            ),
          ),
        ),
      ),
    );

/// Small grey text for headings and notes in a table.
Widget quietText(String text) => Text(
  text,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: TextStyle(fontSize: 13, color: VonkyColors.muted),
);

/// What a worker may do, as one short word under its group's heading.
const permColumns = {
  'see_sizes': 'See',
  'edit_sizes': 'Change',
  'add_cloths': 'Add',
  'edit_customers': 'Change',
  'see_phones': 'Phones',
  'amounts': 'See',
  'edit_amounts': 'Set',
  'see_receipts': 'See',
  'receipts': 'Make',
};
