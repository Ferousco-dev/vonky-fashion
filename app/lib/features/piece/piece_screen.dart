import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/brand/radii.dart';
import '../../data/models.dart';
import '../home/piece_photo.dart';
import '../receipt/open_receipt.dart';
import 'close_corner.dart';
import 'grow_from.dart';
import 'pull_away.dart';
import 'sizes_panel.dart';

/// A cloth, opened: the photo fills the top and its sizes sit on a sheet.
/// The two are one card. It grows out of the cloth's tile, follows the
/// finger when pulled down, and shrinks back into the tile to close.
class PieceScreen extends StatefulWidget {
  const PieceScreen({
    super.key,
    required this.id,
    this.from,
    this.startEditing = false,
  });

  final String id;

  /// Where the cloth's photo sits in the grid.
  final Rect? from;
  final bool startEditing;

  @override
  State<PieceScreen> createState() => _PieceScreenState();
}

class _PieceScreenState extends State<PieceScreen>
    with SingleTickerProviderStateMixin {
  late final _pull = PullAway(
    vsync: this,
    onClose: () => Navigator.of(context).maybePop(),
  );
  CurvedAnimation? _arriving;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _arriving ??= CurvedAnimation(
      parent: ModalRoute.of(context)!.animation!,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _arriving?.dispose();
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arriving = _arriving!;
    return Live(
      builder: (context, store) {
        final piece = store.piece(widget.id);
        if (piece == null) return const SizedBox.shrink();
        return ListenableBuilder(
          listenable: Listenable.merge([arriving, _pull.px]),
          builder: (context, _) {
            final open = arriving.value;
            final away = _pull.away * open;
            return Stack(
              children: [
                Opacity(
                  opacity: (open * (1 - 0.85 * away)).clamp(0.0, 1.0),
                  child: const SizedBox.expand(
                    child: ColoredBox(color: VonkyColors.backdrop),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, _pull.px.value * open),
                  child: Transform.scale(
                    scale: 1 - 0.12 * away,
                    child: GrowFrom(
                      from: widget.from,
                      open: open,
                      radius: Radii.sheet * away,
                      child: _card(piece, arriving, away),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _card(Piece piece, Animation<double> arriving, double away) {
    final pad = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Listener(
      onPointerDown: _pull.down,
      onPointerMove: _pull.move,
      onPointerUp: _pull.up,
      onPointerCancel: _pull.up,
      child: ColoredBox(
        color: VonkyColors.group,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.sizeOf(context).height * 0.68,
              child: PiecePhoto(photoId: piece.photoId, radius: 0),
            ),
            TopCorners(
              showing: arriving,
              away: away,
              onClose: _pull.close,
              onReceipt: AppScope.of(context).can('receipts')
                  ? () => showReceipt(context, piece)
                  : null,
            ),
            // Ends above the keyboard, so the box being typed in is always
            // in view, and stops under the close button.
            Padding(
              padding: EdgeInsets.only(top: pad.top + 62, bottom: keyboard),
              child: DraggableScrollableSheet(
                controller: _pull.sheet,
                initialChildSize: PullAway.rest,
                minChildSize: PullAway.rest,
                maxChildSize: 1,
                snap: true,
                builder: (context, scroll) => SizesPanel(
                  piece: piece,
                  scroll: scroll,
                  sheet: _pull.sheet,
                  startEditing: widget.startEditing,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
