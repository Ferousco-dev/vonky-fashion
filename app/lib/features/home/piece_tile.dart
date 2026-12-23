import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/radii.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models.dart';
import 'piece_photo.dart';

/// One cloth: its photo, who it is for and what it is.
class PieceTile extends StatelessWidget {
  const PieceTile({super.key, required this.piece, required this.onTap});

  final Piece piece;

  /// Called with where the photo sits on screen, so it can grow from there.
  final ValueChanged<Rect?> onTap;

  @override
  Widget build(BuildContext context) {
    BuildContext? photo;
    return Semantics(
      button: true,
      label: '${piece.clientName}, ${piece.kind}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final box = photo?.findRenderObject();
          onTap(
            box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Builder(
                builder: (context) {
                  photo = context;
                  return PiecePhoto(photoId: piece.photoId);
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              piece.clientName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: VonkyColors.ink,
              ),
            ),
            Text(
              piece.kind,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: VonkyColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stands in for a tile while the first sync is bringing the cloths down.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: Skeleton(radius: Radii.photo)),
      SizedBox(height: 10),
      SizedBox(width: 110, height: 13, child: Skeleton(radius: 6)),
      SizedBox(height: 7),
      SizedBox(width: 64, height: 11, child: Skeleton(radius: 6)),
      SizedBox(height: 9),
    ],
  );
}
