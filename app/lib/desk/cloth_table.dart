import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../core/format/numbers.dart';
import '../core/format/when.dart';
import '../data/models.dart';
import '../features/home/piece_photo.dart';
import 'cells.dart';
import 'hover.dart';

/// One customer's cloths as a table. Columns the person may not see
/// (prices, receipts) are left out.
class ClothTable extends StatelessWidget {
  const ClothTable({
    super.key,
    required this.rows,
    required this.by,
    required this.up,
    required this.onSort,
    required this.prices,
    required this.receipts,
    required this.onOpen,
  });

  final List<Piece> rows;
  final String by;
  final bool up;
  final ValueChanged<String> onSort;
  final bool prices;

  /// Cloths with a receipt; null hides the column.
  final Set<String>? receipts;
  final ValueChanged<Piece> onOpen;

  Widget _head(String id, String label, int flex, {bool right = false}) =>
      sortHead(id, label, flex, by: by, up: up, onSort: onSort, right: right);

  Widget _row(Piece p) => Hover(
    onTap: () => onOpen(p),
    radius: 10,
    child: Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: VonkyColors.line, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 30,
            child: PiecePhoto(photoId: p.photoId, radius: 6),
          ),
          const SizedBox(width: 6),
          tableCell(tableText(p.kind, strong: true), 4),
          if (prices)
            tableCell(
              tableText(p.amount == null ? '\u2013' : money(p.amount!)),
              3,
              right: true,
            ),
          tableCell(
            tableText('${p.versions}', quiet: p.versions == 0),
            2,
            right: true,
          ),
          if (receipts != null)
            tableCell(
              tableText(
                receipts!.contains(p.id) ? 'Made' : '\u2013',
                quiet: true,
              ),
              2,
            ),
          tableCell(
            tableText(
              p.createdAt == null
                  ? ''
                  : when(DateTime.fromMillisecondsSinceEpoch(p.createdAt!)),
              quiet: true,
            ),
            3,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(44, 0, 8, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: VonkyColors.line)),
        ),
        child: Row(
          children: [
            _head('cloth', 'Cloth', 4),
            if (prices) _head('amount', 'Amount', 3, right: true),
            _head('sizes', 'Sizes saved', 2, right: true),
            if (receipts != null)
              tableCell(tableText('Receipt', quiet: true), 2),
            _head('added', 'Added', 3),
          ],
        ),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: tableText('Nothing here yet.', quiet: true))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: rows.length,
                itemBuilder: (_, i) => _row(rows[i]),
              ),
      ),
    ],
  );
}
