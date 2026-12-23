import 'package:flutter/cupertino.dart';

import '../../data/models.dart';
import '../../data/receipt.dart';
import 'receipt_screen.dart';

/// Opens the receipt for a cloth, carrying on from where it was left.
/// With [view], it shows that earlier version instead, which cannot be
/// changed.
Future<void> showReceipt(BuildContext context, Piece piece, {Receipt? view}) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => ReceiptScreen(piece: piece, view: view),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
