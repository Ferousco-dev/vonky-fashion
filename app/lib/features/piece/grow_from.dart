import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../core/brand/radii.dart';

/// Grows its child out of a tile in the grid and shrinks it back there.
/// The child is one card, so what sits under the photo arrives with it
/// instead of sliding in on its own.
class GrowFrom extends StatelessWidget {
  const GrowFrom({
    super.key,
    required this.from,
    required this.open,
    required this.radius,
    required this.child,
  });

  /// Where the tile's photo sits on screen. Without it the child fades in.
  final Rect? from;

  /// 0 at the tile, 1 when fully open.
  final double open;

  /// Corner size to keep even when fully open (used while pulling away).
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final from = this.from;
    if (from == null) {
      return Opacity(
        opacity: open.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - open) * 60),
          child: child,
        ),
      );
    }
    final small = from.width / size.width;
    final corner = lerpDouble(Radii.photo / small, 0, open)!;
    return Transform.translate(
      offset: Offset.lerp(from.topLeft, Offset.zero, open)!,
      child: Transform.scale(
        scale: lerpDouble(small, 1, open),
        alignment: Alignment.topLeft,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: size.width,
            height: lerpDouble(from.height / small, size.height, open),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                corner > radius ? corner : radius,
              ),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: size.height,
                maxHeight: size.height,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
