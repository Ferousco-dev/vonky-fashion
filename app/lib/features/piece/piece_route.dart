import 'package:flutter/widgets.dart';

import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/wide.dart';
import '../create/new_piece_sheet.dart';
import 'piece_screen.dart';

/// Opens a cloth. On a phone its photo grows from where it was tapped to
/// fill the screen. On a wide window it opens as a panel at the right,
/// with the grid still in view beside it.
Future<void> openPiece(
  BuildContext context,
  String id, {
  bool edit = false,
  Rect? from,
}) {
  final calm = MediaQuery.disableAnimationsOf(context);
  final wide = isWide(context);
  return overTabs(
    () => Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: wide,
        barrierLabel: wide ? 'Close' : null,
        barrierColor: wide ? VonkyColors.scrim : null,
        transitionDuration: Duration(milliseconds: calm ? 0 : 460),
        reverseTransitionDuration: Duration(milliseconds: calm ? 0 : 380),
        pageBuilder: (_, _, _) => wide
            ? _SidePanel(
                child: PieceScreen(id: id, startEditing: edit),
              )
            : PieceScreen(id: id, from: from, startEditing: edit),
      ),
    ),
  );
}

/// A phone-wide column down the right edge of the window.
class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.of(context);
    const width = 460.0;
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: width,
        // What is inside lays itself out as if the panel were the screen.
        child: MediaQuery(
          data: window.copyWith(size: Size(width, window.size.height)),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}

/// Asks for a new cloth, then opens it.
Future<void> addPiece(BuildContext context) async {
  final id = await showNewPiece(context);
  // Straight to the sizes, with the form already open.
  if (id != null && context.mounted) openPiece(context, id, edit: true);
}
