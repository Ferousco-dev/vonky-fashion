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

  static const _sizes = 92.0;
  static const _receipt = 62.0;

  Widget _head(String id, String label, {double? width, bool right = false}) =>
      sortHead(
        id,
        label,
        width: width,
        by: by,
        up: up,
        onSort: onSort,
        right: right,
      );

  Widget _row(Piece p, {required bool sizes, required bool made}) => Hover(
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
          tableCell(tableText(p.kind, strong: true)),
          if (prices)
            tableCell(
              tableText(p.amount == null ? '\u2013' : money(p.amount!)),
              width: moneyWidth,
              right: true,
            ),
          if (sizes)
            tableCell(
              tableText('${p.versions}', quiet: p.versions == 0),
              width: _sizes,
              right: true,
            ),
          if (made)
            tableCell(
              tableText(
                receipts!.contains(p.id) ? 'Made' : '\u2013',
                quiet: true,
              ),
              width: _receipt,
            ),
          tableCell(
            tableText(
              p.createdAt == null
                  ? ''
                  : when(DateTime.fromMillisecondsSinceEpoch(p.createdAt!)),
              quiet: true,
            ),
            width: dateWidth,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // In a small window the columns said elsewhere go first: receipts are
      // drawn beside this table, and an opened cloth shows its history.
      final left =
          box.maxWidth - 52 - nameWidth - dateWidth - (prices ? moneyWidth : 0);
      final sizes = left >= _sizes;
      final made = receipts != null && left >= _sizes + _receipt;
      return _table(sizes: sizes, made: made);
    },
  );

  Widget _table({required bool sizes, required bool made}) => Column(
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(44, 0, 8, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: VonkyColors.line)),
        ),
        child: Row(
          children: [
            _head('cloth', 'Cloth'),
            if (prices)
              _head('amount', 'Amount', width: moneyWidth, right: true),
            if (sizes)
              _head('sizes', 'Sizes saved', width: _sizes, right: true),
            if (made)
              tableCell(tableText('Receipt', quiet: true), width: _receipt),
            _head('added', 'Added', width: dateWidth),
          ],
        ),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: tableText('Nothing here yet.', quiet: true))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: rows.length,
                itemBuilder: (_, i) => _row(rows[i], sizes: sizes, made: made),
              ),
      ),
    ],
  );
}
