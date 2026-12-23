// Draws the app icon from the mark: white on black, 1024 pixels.
// Run: flutter test tool/make_icon_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/brand/colors.dart';
import 'package:vonky_measure/core/brand/mark.dart';

void main() {
  testWidgets('writes build/icon.png', (tester) async {
    await tester.runAsync(() async {
      const side = 1024.0;
      const width = side * 0.56;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder)
        ..drawRect(
          const ui.Rect.fromLTWH(0, 0, side, side),
          ui.Paint()..color = VonkyColors.backdrop,
        )
        ..translate((side - width) / 2, (side - width * VonkyMark.ratio) / 2)
        ..scale(width / 1000)
        ..drawPath(VonkyMark.shape(), ui.Paint()..color = VonkyColors.onPhoto);
      canvas.save();
      final image = await recorder.endRecording().toImage(1024, 1024);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/icon.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
