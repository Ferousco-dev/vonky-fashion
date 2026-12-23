import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';

/// A rubber stamp pressed on the receipt: the shop's name around a double
/// ring, and in the middle whether the cloth is paid for. It sits a little
/// crooked and the ink is uneven, as a real stamp is.
class PaperStamp extends StatelessWidget {
  const PaperStamp({super.key, required this.shop, required this.word});

  /// Written around the ring.
  final String shop;

  /// Written across the middle, e.g. PAID.
  final String word;

  /// What the stamp says for these sums. Null means no stamp yet.
  static String? wordFor({required int total, required int paid}) {
    if (total <= 0) return null;
    if (paid >= total) return 'PAID';
    return paid > 0 ? 'PART PAID' : 'NOT PAID';
  }

  static const size = 104.0;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Stamp: $word',
    child: Transform.rotate(
      angle: -0.21,
      child: CustomPaint(
        size: const Size.square(size),
        painter: _Stamp(shop.toUpperCase(), word),
      ),
    ),
  );
}

class _Stamp extends CustomPainter {
  const _Stamp(this.shop, this.word);

  final String shop;
  final String word;

  TextPainter _letters(String text, double size, {double space = 0}) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: space,
            color: VonkyColors.stampInk,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final ring = Paint()
      ..color = VonkyColors.stampInk
      ..style = PaintingStyle.stroke;
    canvas
      ..saveLayer(Offset.zero & size, Paint())
      ..drawCircle(c, r - 2, ring..strokeWidth = 3)
      ..drawCircle(c, r - 7, ring..strokeWidth = 1)
      ..drawCircle(c, r - 25, ring..strokeWidth = 1);

    // The shop's name around the top of the ring, one letter at a time,
    // and three stars around the bottom.
    final ringText = shop.length > 22 ? shop.substring(0, 22) : shop;
    _around(canvas, c, r - 16, ringText, top: true);
    _around(canvas, c, r - 16, '\u2605 \u2605 \u2605', top: false);

    // The word across the middle, on a band between two lines.
    var size_ = 17.0;
    var middle = _letters(word, size_, space: 1);
    while (middle.width > (r - 25) * 2 - 8 && size_ > 8) {
      middle = _letters(word, size_ -= 1, space: 1);
    }
    middle.paint(canvas, c - Offset(middle.width / 2, middle.height / 2));
    final half = middle.width / 2 + 2;
    for (final dy in [-middle.height / 2 - 2, middle.height / 2 + 2]) {
      canvas.drawLine(
        c + Offset(-half, dy),
        c + Offset(half, dy),
        ring..strokeWidth = 1.2,
      );
    }

    // Uneven ink: a few specks where the rubber did not touch the paper.
    final gaps = Paint()..blendMode = BlendMode.dstOut;
    final random = math.Random(shop.hashCode ^ word.hashCode);
    for (var i = 0; i < 70; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawCircle(at, 0.4 + random.nextDouble() * 1.3, gaps);
    }
    canvas.restore();
  }

  void _around(
    Canvas canvas,
    Offset c,
    double radius,
    String text, {
    required bool top,
  }) {
    const step = 0.2;
    final start = -(text.length - 1) * step / 2;
    for (var i = 0; i < text.length; i++) {
      final letter = _letters(text[i], 9.5);
      final turn = start + i * step;
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(top ? turn : -turn)
        ..translate(0, top ? -radius : radius);
      letter.paint(canvas, Offset(-letter.width / 2, -letter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Stamp old) => old.shop != shop || old.word != word;
}
