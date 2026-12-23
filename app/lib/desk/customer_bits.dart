import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../data/models.dart';
import '../data/receipt.dart';

/// A white card with a small title, for one part of a page.
Widget deskCard(String title, Widget child) => Container(
  padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
  clipBehavior: Clip.antiAlias,
  decoration: BoxDecoration(
    color: VonkyColors.white,
    borderRadius: BorderRadius.circular(18),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: VonkyColors.ink,
          ),
        ),
      ),
      Expanded(child: child),
    ],
  ),
);

/// A cloth and the newest receipt made for it.
typedef ClothReceipt = ({Piece piece, KeptReceipt kept});
