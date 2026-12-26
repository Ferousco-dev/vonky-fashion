import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../app/while_allowed.dart';
import '../../core/layout/wide.dart';
import '../../data/models.dart';
import '../../data/receipt.dart';
import 'receipt_screen.dart';

/// Opens the receipt for a cloth, carrying on from where it was left.
/// With [view], it shows that earlier version instead, which cannot be
/// changed. On a computer Esc closes it.
Future<void> showReceipt(BuildContext context, Piece piece, {Receipt? view}) =>
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        barrierDismissible: desktop,
        // Closes by itself if the admin takes receipts away meanwhile.
        pageBuilder: (_, _, _) => WhileAllowed(
          may: (scope) => scope.can('receipts') || scope.can('see_receipts'),
          child: ReceiptScreen(piece: piece, view: view),
        ),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );

/// True when this person may open the receipt for [piece]: to make one, or
/// to look at one that someone already made.
bool mayOpenReceipt(BuildContext context, Piece piece) {
  final scope = AppScope.of(context);
  return scope.can('receipts') ||
      (scope.can('see_receipts') && scope.store.receipts(piece.id).isNotEmpty);
}
