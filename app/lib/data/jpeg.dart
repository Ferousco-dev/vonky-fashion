import 'dart:math';
import 'dart:typed_data';

import 'jpeg_bits.dart';

/// Writes [rgba] pixels as a JPEG. The file holds the picture and nothing
/// else: no place, no time, no camera.
Uint8List writeJpeg(Uint8List rgba, int width, int height, {int quality = 82}) {
  final scale = quality < 50 ? 5000 / quality : 200 - quality * 2;
  Uint8List steps(String base) => Uint8List.fromList([
    for (final s in hex(base)) ((s * scale + 50) ~/ 100).clamp(1, 255),
  ]);
  final light = steps(lightSteps);
  final colour = steps(colourSteps);
  final out = JpegBits();
  void part(int mark, List<int> body) => out.bytes
    ..add([0xff, mark, (body.length + 2) >> 8, (body.length + 2) & 0xff])
    ..add(body);
  final size = [height >> 8, height & 0xff, width >> 8, width & 0xff];

  out.bytes.add([0xff, 0xd8]);
  part(0xe0, [0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]);
  part(0xdb, [0, ...light, 1, ...colour]);
  // Colour is kept at half the detail of light, as cameras do.
  part(0xc0, [8, ...size, 3, 1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1]);
  part(0xc4, [0, ...hex(firstCounts), ...hex(firstCodes)]);
  part(0xc4, [0x10, ...hex(restCounts), ...hex(restCodes)]);
  part(0xda, [3, 1, 0, 2, 0, 3, 0, 0, 63, 0]);

  // One of the three layers (light, blue, red) at a pixel, edges repeated.
  double at(int layer, int x, int y) {
    final int row = min(y, height - 1);
    final int column = min(x, width - 1);
    final i = (row * width + column) * 4;
    final (r, g, b) = (rgba[i], rgba[i + 1], rgba[i + 2]);
    return switch (layer) {
      0 => 0.299 * r + 0.587 * g + 0.114 * b - 128,
      1 => -0.168736 * r - 0.331264 * g + 0.5 * b,
      _ => 0.5 * r - 0.418688 * g - 0.081312 * b,
    };
  }

  final block = Float64List(64);
  final last = [0, 0, 0];
  for (var top = 0; top < height; top += 16) {
    for (var left = 0; left < width; left += 16) {
      for (var n = 0; n < 4; n++) {
        for (var i = 0; i < 64; i++) {
          final x = left + (n & 1) * 8 + (i & 7);
          block[i] = at(0, x, top + (n >> 1) * 8 + (i >> 3));
        }
        last[0] = out.block(block, light, last[0]);
      }
      for (var layer = 1; layer < 3; layer++) {
        for (var i = 0; i < 64; i++) {
          final (x, y) = (left + (i & 7) * 2, top + (i >> 3) * 2);
          final upper = at(layer, x, y) + at(layer, x + 1, y);
          final lower = at(layer, x, y + 1) + at(layer, x + 1, y + 1);
          block[i] = (upper + lower) / 4;
        }
        last[layer] = out.block(block, colour, last[layer]);
      }
    }
  }
  return out.finish();
}
