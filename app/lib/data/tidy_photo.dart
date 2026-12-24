import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../core/brand/colors.dart';
import 'jpeg.dart';

/// The longest side of a photo we keep, and how finely it is saved.
const photoSide = 1600;
const photoQuality = 82;

/// A picked picture made ready to keep: turned the right way up, no bigger
/// than [photoSide], and without the place or time it was taken. Throws when
/// it is not a picture we can open.
Future<Uint8List> tidyPhoto(Uint8List picked) async {
  final codec = await ui.instantiateImageCodec(picked);
  final whole = (await codec.getNextFrame()).image;
  codec.dispose();
  final scale = min(1.0, photoSide / max(whole.width, whole.height));
  final width = max(1, (whole.width * scale).round());
  final height = max(1, (whole.height * scale).round());

  final recorder = ui.PictureRecorder();
  final room = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  ui.Canvas(recorder)
    // A JPEG has no see-through parts, so they become white.
    ..drawRect(room, ui.Paint()..color = VonkyColors.paper)
    ..drawImageRect(
      whole,
      ui.Rect.fromLTWH(0, 0, whole.width.toDouble(), whole.height.toDouble()),
      room,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
  final drawing = recorder.endRecording();
  final small = await drawing.toImage(width, height);
  drawing.dispose();
  whole.dispose();
  final pixels = await small.toByteData();
  small.dispose();
  return compute(_write, (pixels!.buffer.asUint8List(), width, height));
}

Uint8List _write((Uint8List, int, int) picture) =>
    writeJpeg(picture.$1, picture.$2, picture.$3, quality: photoQuality);
