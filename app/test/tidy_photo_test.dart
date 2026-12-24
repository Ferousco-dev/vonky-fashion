import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/jpeg.dart';
import 'package:vonky_measure/data/tidy_photo.dart';
import 'package:vonky_measure/features/create/pick_photo.dart';

typedef Rgb = (int, int, int);

/// A picture painted by [paint], as raw pixels.
Uint8List painted(int width, int height, Rgb Function(int x, int y) paint) {
  final all = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i++) {
    final (r, g, b) = paint(i % width, i ~/ width);
    all.setAll(i * 4, [r, g, b, 255]);
  }
  return all;
}

Future<(int, int, Uint8List)> opened(Uint8List file) async {
  final codec = await ui.instantiateImageCodec(file);
  final image = (await codec.getNextFrame()).image;
  final pixels = await image.toByteData();
  return (image.width, image.height, pixels!.buffer.asUint8List());
}

Rgb pixel((int, int, Uint8List) picture, int x, int y) {
  final i = (y * picture.$1 + x) * 4;
  return (picture.$3[i], picture.$3[i + 1], picture.$3[i + 2]);
}

Matcher near(Rgb want) => predicate<Rgb>(
  (got) =>
      (got.$1 - want.$1).abs() < 12 &&
      (got.$2 - want.$2).abs() < 12 &&
      (got.$3 - want.$3).abs() < 12,
  'is close to $want',
);

const _red = (200, 30, 30), _blue = (30, 30, 200);

/// A photo as a phone saves it: red on the left and blue on the right, a
/// note to turn it a quarter to the right, and the place it was taken.
Uint8List phonePhoto(int width, int height) {
  final plain = writeJpeg(
    painted(width, height, (x, _) => x < width / 2 ? _red : _blue),
    width,
    height,
  );
  final note = [
    ...ascii.encode('Exif'), 0, 0, // then a big-endian TIFF block
    ...ascii.encode('MM'), 0, 42, 0, 0, 0, 8,
    0, 2, // two facts: which way up, and where the place is written
    0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, 6, 0, 0,
    0x88, 0x25, 0, 4, 0, 0, 0, 1, 0, 0, 0, 38,
    0, 0, 0, 0,
    0, 1, // one fact about the place: north
    0, 1, 0, 2, 0, 0, 0, 2, ...ascii.encode('N'), 0, 0, 0,
    0, 0, 0, 0,
  ];
  return Uint8List.fromList([
    ...plain.take(2),
    0xff, 0xe1, 0, note.length + 2, ...note, //
    ...plain.skip(2),
  ]);
}

bool hasNote(Uint8List file) => latin1.decode(file).contains('Exif');

void main() {
  test('a written JPEG opens and looks like what went in', () async {
    for (final (w, h) in [(1, 1), (17, 33), (160, 96)]) {
      Rgb paint(int x, int y) => (40 + x, 200 - y, 60 + (x + y) ~/ 2);
      final picture = await opened(writeJpeg(painted(w, h, paint), w, h));
      expect((picture.$1, picture.$2), (w, h));
      for (final (x, y) in [(0, 0), (w ~/ 2, h ~/ 2), (w - 1, h - 1)]) {
        expect(pixel(picture, x, y), near(paint(x, y)), reason: '$w x $h');
      }
    }
  });

  test('a photo is turned upright and forgets where it was taken', () async {
    final photo = phonePhoto(160, 80);
    expect(hasNote(photo), isTrue);
    final tidy = await tidyPhoto(photo);
    expect(hasNote(tidy), isFalse);
    final picture = await opened(tidy);
    expect((picture.$1, picture.$2), (80, 160));
    expect(pixel(picture, 40, 20), near(_red));
    expect(pixel(picture, 40, 140), near(_blue));
  });

  test(
    'a big photo is made smaller and a small one is left its size',
    () async {
      final big = await opened(await tidyPhoto(phonePhoto(3200, 1200)));
      expect((big.$1, big.$2), (600, photoSide));
      expect(pixel(big, 300, 200), near(_red));
      final small = await opened(await tidyPhoto(phonePhoto(64, 32)));
      expect((small.$1, small.$2), (32, 64));
    },
  );

  test('see-through parts become white', () async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder);
    final clear = await recorder.endRecording().toImage(20, 20);
    final png = await clear.toByteData(format: ui.ImageByteFormat.png);
    final picture = await opened(await tidyPhoto(png!.buffer.asUint8List()));
    expect(pixel(picture, 10, 10), near((255, 255, 255)));
  });

  test('a file that is no picture is refused', () {
    final file = Uint8List.fromList(utf8.encode('not a picture at all'));
    expect(tidyPhoto(file), throwsException);
  });

  group('picking a photo', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('vonky-pick'));
    tearDown(() => folder.deleteSync(recursive: true));

    /// Picks [file] through the app, as [platform], and gives back the bytes.
    Future<Uint8List?> pick(
      WidgetTester tester,
      TargetPlatform platform,
      Uint8List file,
    ) async {
      final path = '${folder.path}/photo.jpg';
      File(path).writeAsBytesSync(file);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/image_picker'),
        (_) async => path,
      );
      debugDefaultTargetPlatformOverride = platform;
      late BuildContext page;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              page = context;
              return const Scaffold();
            },
          ),
        ),
      );
      Uint8List? got;
      await tester.runAsync(() async {
        final picking = pickPhoto(page);
        if (platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS) {
          await tester.pumpAndSettle();
          await tester.tap(find.text('Choose a photo'));
          await tester.pumpAndSettle();
        }
        got = await picking;
      });
      await tester.pump();
      debugDefaultTargetPlatformOverride = null;
      return got;
    }

    for (final platform in [
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.android,
    ]) {
      testWidgets('leaves the place out on ${platform.name}', (tester) async {
        final got = await pick(tester, platform, phonePhoto(160, 80));
        expect(got, isNotNull);
        expect(hasNote(got!), isFalse);
      });
    }

    testWidgets('says so when the file will not open', (tester) async {
      final broken = Uint8List.fromList(utf8.encode('not a picture at all'));
      expect(await pick(tester, TargetPlatform.windows, broken), isNull);
      expect(
        find.text('That photo could not open. Try another.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
    });
  });
}
