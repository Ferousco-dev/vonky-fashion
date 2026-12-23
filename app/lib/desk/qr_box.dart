import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import '../core/brand/colors.dart';

/// A QR code for [data], drawn in the app's own ink.
class QrBox extends StatelessWidget {
  const QrBox(this.data, {super.key, this.size = 84});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'QR code',
    child: CustomPaint(
      size: Size.square(size),
      painter: _Dots(
        QrImage(
          QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
        ),
        VonkyColors.ink,
      ),
    ),
  );
}

class _Dots extends CustomPainter {
  _Dots(this.code, this.ink);

  final QrImage code;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final n = code.moduleCount;
    final cell = size.width / n;
    final paint = Paint()..color = ink;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!code.isDark(y, x)) continue;
        // A hair of overlap, so no gaps show between squares.
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.ink != ink || old.code != code;
}
