import 'dart:math';

import 'package:flutter/widgets.dart';

import '../app/scope.dart';
import '../data/customers.dart';
import '../data/receipt.dart';
import '../features/piece/piece_route.dart';
import '../features/receipt/open_receipt.dart';
import 'cells.dart';
import 'cloth_table.dart';
import 'customer_bits.dart';
import 'customer_head.dart';
import 'receipt_wall.dart';
import 'sort.dart';

/// The cloths take half of a page [wide], or more when their columns need
/// it and the receipts beside them still have room.
double _tableWidth(double wide) =>
    max((wide - 16) / 2, (wide - 246).clamp(400, 492));

/// Everything about one customer: who they are, their cloths and sizes,
/// and the receipts made for them.
class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key, required this.id, required this.onBack});

  final String id;
  final VoidCallback onBack;

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  String _by = 'added';
  bool _up = false;

  @override
  Widget build(BuildContext context) => Live(
    builder: (context, store) {
      final scope = AppScope.of(context);
      final c = store.customer(widget.id);
      final cloths = sorted(store.piecesOf(widget.id), _by, up: _up);
      final receipts = <ClothReceipt>[
        if (scope.can('see_receipts'))
          for (final piece in cloths)
            for (final kept in store.receipts(piece.id).take(1))
              (piece: piece, kept: kept),
      ];
      return Padding(
        padding: EdgeInsets.fromLTRB(
          28,
          MediaQuery.paddingOf(context).top + 8,
          28,
          20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            backLink('Customers', widget.onBack),
            const SizedBox(height: 12),
            Row(
              children: [
                initial(c?.name ?? '', size: 56),
                const SizedBox(width: 16),
                Expanded(child: customerTitle(c, prices: scope.can('amounts'))),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: scope.can('see_receipts')
                          ? _tableWidth(box.maxWidth)
                          : box.maxWidth,
                      child: deskCard(
                        'Cloths',
                        ClothTable(
                          rows: cloths,
                          by: _by,
                          up: _up,
                          onSort: (column) => setState(() {
                            _up = _by == column ? !_up : true;
                            _by = column;
                          }),
                          prices: scope.can('amounts'),
                          receipts: scope.can('see_receipts')
                              ? store.withReceipt()
                              : null,
                          onOpen: (piece) => openPiece(context, piece.id),
                        ),
                      ),
                    ),
                    if (scope.can('see_receipts')) ...[
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(6, 16, 0, 10),
                              child: tableText('Receipts', strong: true),
                            ),
                            Expanded(
                              child: ReceiptWall(
                                rows: receipts,
                                onOpen: (row) =>
                                    showReceipt(context, row.piece),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
