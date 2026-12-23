import 'package:flutter/widgets.dart';

import '../features/receipt/receipt_form.dart';
import '../features/receipt/receipt_paper.dart';
import 'cells.dart';
import 'customer_bits.dart';

/// A customer's receipts as paper, in columns that do not line up, the
/// way the cloths are laid out. Click one to open it full size.
class ReceiptWall extends StatelessWidget {
  const ReceiptWall({super.key, required this.rows, required this.onOpen});

  final List<ClothReceipt> rows;
  final ValueChanged<ClothReceipt> onOpen;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Center(child: tableText('No receipts yet.', quiet: true));
    }
    return LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth / 230).floor().clamp(1, 4);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      // Every other column starts lower.
                      SizedBox(height: c.isOdd ? 44 : 0),
                      for (var i = c; i < rows.length; i += columns)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 26),
                          child: _Paper(
                            key: ValueKey(rows[i].piece.id),
                            row: rows[i],
                            onTap: () => onOpen(rows[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// One receipt, drawn small. It cannot be typed on here.
class _Paper extends StatefulWidget {
  const _Paper({super.key, required this.row, required this.onTap});

  final ClothReceipt row;
  final VoidCallback onTap;

  @override
  State<_Paper> createState() => _PaperState();
}

class _PaperState extends State<_Paper> {
  late ReceiptForm _form = _read();

  ReceiptForm _read() =>
      ReceiptForm.kept(widget.row.kept.receipt, locked: true);

  @override
  void didUpdateWidget(_Paper old) {
    super.didUpdateWidget(old);
    if (old.row.kept.at == widget.row.kept.at) return;
    _form.dispose();
    _form = _read();
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.row.kept.receipt.number,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        // The paper itself ignores the pointer, so the tile takes the click.
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: IgnorePointer(
            child: ExcludeSemantics(child: ReceiptPaper(form: _form)),
          ),
        ),
      ),
    ),
  );
}
