import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../core/brand/colors.dart';
import '../core/format/numbers.dart';
import '../core/format/when.dart';
import '../data/customers.dart';
import '../features/create/choices.dart';
import 'cells.dart';
import 'hover.dart';

/// A small "back" link at the top of a page that opened from a list.
Widget backLink(String label, VoidCallback onTap) => Align(
  alignment: Alignment.centerLeft,
  child: Hover(
    onTap: onTap,
    radius: 10,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            size: 16,
            color: VonkyColors.muted,
          ),
          const SizedBox(width: 4),
          tableText(label, quiet: true),
        ],
      ),
    ),
  ),
);

/// A customer's name, and one quiet line about them under it.
Widget customerTitle(Customer? c, {required bool prices}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      c?.name ?? 'This customer is gone',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 28,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w900,
        color: VonkyColors.ink,
      ),
    ),
    const SizedBox(height: 2),
    Text(
      [
        ?c?.phone,
        ?ageGroups[c?.ageGroup],
        if (c != null) plural(c.cloths, 'cloth', 'cloths'),
        if (prices && c?.total != null) '${money(c!.total!)} agreed',
        if (c != null)
          'Since ${when(DateTime.fromMillisecondsSinceEpoch(c.createdAt))}',
      ].join('  \u00B7  '),
      maxLines: 1,
      style: TextStyle(fontSize: 14, color: VonkyColors.muted),
    ),
  ],
);
