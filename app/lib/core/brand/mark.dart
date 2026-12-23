import 'package:flutter/widgets.dart';

import 'colors.dart';

/// The Vonky Fashion mark: a V whose right arm runs on into an F.
/// Drawn from the owner's logo, so it is sharp at any size. Every screen
/// that shows the logo uses this one widget.
class VonkyMark extends StatelessWidget {
  const VonkyMark({super.key, this.size = 84, this.color});

  /// The width. The mark is a little less tall than it is wide.
  final double size;

  /// The text colour unless set, for example light over a photo.
  final Color? color;

  /// The mark's own grid: 1000 wide, 610 tall.
  static const ratio = 610 / 1000;

  static Path shape() => Path()
    ..addPolygon(const [
      Offset(0, 0),
      Offset(210, 0),
      Offset(355, 245),
      Offset(500, 0),
      Offset(1000, 0),
      Offset(885, 200),
      Offset(615, 200),
      Offset(360, 610),
    ], true)
    ..addPolygon(const [
      Offset(630, 278),
      Offset(840, 278),
      Offset(745, 460),
      Offset(530, 460),
    ], true);

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Vonky Fashion',
    image: true,
    child: CustomPaint(
      size: Size(size, size * ratio),
      painter: _MarkPainter(color ?? VonkyColors.ink),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 1000)
      ..drawPath(VonkyMark.shape(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
