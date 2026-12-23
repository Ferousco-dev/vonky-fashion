import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/format/numbers.dart';
import '../../core/format/when.dart';
import '../../core/layout/choices.dart';
import '../../data/models.dart';
import '../../data/receipt.dart';
import 'open_receipt.dart';

/// What the clock button does: lets the admin pick an earlier version of
/// a cloth's receipt to look at. Null when the person is not the admin or
/// there is nothing earlier, and then the button is left out.
VoidCallback? earlierVersions(BuildContext context, Piece piece) {
  final scope = AppScope.of(context);
  if (!(scope.account?.me?.admin ?? true)) return null;
  final versions = scope.store.receipts(piece.id);
  if (versions.length < 2) return null;
  return () async {
    final picked = await showChoices<Receipt>(
      context,
      title: 'Earlier versions',
      choices: [
        for (final v in versions.skip(1).take(8))
          (
            label: '${when(v.at)}, \u20A6${grouped(v.receipt.amount)}',
            icon: CupertinoIcons.clock,
            value: v.receipt,
          ),
      ],
    );
    if (picked == null || !context.mounted) return;
    await showReceipt(context, piece, view: picked);
  };
}
