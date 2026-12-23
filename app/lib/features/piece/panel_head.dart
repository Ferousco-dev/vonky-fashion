import 'package:flutter/cupertino.dart';

import '../../core/brand/colors.dart';
import '../../core/widgets/round_button.dart';
import '../../data/models.dart';
import '../create/choices.dart';

/// The grabber, who the cloth is for, and the pen (a tick while editing).
class PanelHead extends StatelessWidget {
  const PanelHead({
    super.key,
    required this.piece,
    required this.note,
    required this.editing,
    required this.onPen,
  });

  final Piece piece;
  final String? note;
  final bool editing;

  /// Null when the person may not change sizes: the pen is left out.
  final VoidCallback? onPen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: EdgeInsets.only(top: 8),
        child: SizedBox(
          width: 36,
          height: 5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: VonkyColors.line,
              borderRadius: BorderRadius.all(Radius.circular(3)),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 16, 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    piece.clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: VonkyColors.ink,
                    ),
                  ),
                  Text(
                    note ?? [piece.kind, ?ageGroups[piece.ageGroup]].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, color: VonkyColors.muted),
                  ),
                ],
              ),
            ),
            if (onPen != null)
              RoundButton(
                icon: editing
                    ? CupertinoIcons.checkmark_alt
                    : CupertinoIcons.pencil,
                label: editing ? 'Done' : 'Edit the sizes',
                filled: editing,
                onPressed: onPen,
              ),
          ],
        ),
      ),
    ],
  );
}
