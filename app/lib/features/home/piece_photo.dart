import '../../core/brand/radii.dart';
import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/widgets/skeleton.dart';

/// A cloth's photo from this device. Until the file has arrived from the
/// cloud, a skeleton stands in for it.
class PiecePhoto extends StatelessWidget {
  const PiecePhoto({
    super.key,
    required this.photoId,
    this.radius = Radii.photo,
  });

  final String? photoId;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final files = AppScope.of(context).files;
    final blank = ColoredBox(color: VonkyColors.skeleton);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ValueListenableBuilder(
        valueListenable: files.arrived,
        builder: (context, _, _) {
          final id = photoId;
          if (id == null) return blank;
          if (!files.has(id)) return const Skeleton();
          return Image(
            // Decoded no bigger than a tile needs, to save memory.
            image: ResizeImage.resizeIfNeeded(900, null, files.image(id)),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => blank,
          );
        },
      ),
    );
  }
}
