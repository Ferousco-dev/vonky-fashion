import 'package:flutter/cupertino.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/radii.dart';
import '../home/piece_photo.dart';

/// Your photo in a circle. Until there is one, a plain grey person.
class Face extends StatelessWidget {
  const Face({super.key, required this.photoId, required this.name});

  static const size = 96.0;

  final String? photoId;
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: VonkyColors.group, shape: BoxShape.circle),
    child: photoId != null
        ? PiecePhoto(photoId: photoId, radius: Radii.sheet * 2)
        // No photo yet: the plain grey person Apple uses.
        : DecoratedBox(
            decoration: BoxDecoration(
              color: VonkyColors.skeleton,
              shape: BoxShape.circle,
            ),
            child: Icon(
              CupertinoIcons.person_fill,
              size: size * 0.58,
              color: VonkyColors.hint,
            ),
          ),
  );
}
