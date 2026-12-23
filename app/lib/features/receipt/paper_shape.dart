import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';

/// The line of dashes between parts of the receipt, measured from the
/// design: dashes 9.85 long, 3.28 apart, 24 in from each side.
class PaperDashes extends StatelessWidget {
  const PaperDashes({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 28,
    width: double.infinity,
    child: CustomPaint(painter: _Dashes()),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = VonkyColors.paperInk
      ..strokeWidth = 1.08;
    const dash = 9.85, gap = 3.28, y = 13.46;
    for (var x = 24.0; x < size.width - 24; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width - 24);
      canvas.drawLine(Offset(x, y), Offset(end, y), pen);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}

/// The outline of the paper: gently rounded at the top, and along the
/// bottom the row of small arches a till's cutter leaves, as in the design.
class PaperEdge extends CustomClipper<Path> {
  const PaperEdge();

  /// Measures from the design, for paper 350 wide: where the first arch
  /// starts, how far apart arches are, and how tall each is.
  static const _first = 6.25, _step = 26.233, _rise = 7.19;

  @override
  Path getClip(Size size) {
    final k = size.width / 350;
    final h = size.height;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, 0, size.width, h),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
      );
    final bites = Path();
    for (var s = _first; s < 350; s += _step) {
      // One arch, 20.55 wide, with the same curves as the design.
      bites
        ..moveTo(s * k, h)
        ..cubicTo(
          (s + 4.03) * k,
          h - 2.03 * k,
          (s + 5.94) * k,
          h - _rise * k,
          (s + 10.57) * k,
          h - _rise * k,
        )
        ..cubicTo(
          (s + 15.87) * k,
          h - _rise * k,
          (s + 16.89) * k,
          h - 2 * k,
          (s + 20.55) * k,
          h,
        )
        ..close();
    }
    return Path.combine(PathOperation.difference, path, bites);
  }

  @override
  bool shouldReclip(PaperEdge oldClipper) => false;
}
