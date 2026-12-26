import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vonky_measure/data/account.dart';
import 'package:vonky_measure/data/install_step.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/prefs.dart';
import 'package:vonky_measure/data/self_update.dart';
import 'package:vonky_measure/data/sha256.dart';
import 'package:vonky_measure/data/updates.dart';

/// A device's install step that only writes down what it was handed.
class FakeStep implements InstallStep {
  FakeStep(this.root);

  final Directory root;
  final handed = <List<int>>[];
  var downloads = 0;
  var answer = Installed.ready;

  @override
  String get fileName => 'Vonky.apk';

  @override
  bool again = true;

  Directory get _folder => Directory('${root.path}/updates');

  @override
  Future<Directory> folder() async {
    downloads++;
    await clear();
    return _folder..createSync();
  }

  @override
  Future<Installed> install(File package, String sha256) async {
    handed.add(package.readAsBytesSync());
    return answer;
  }

  @override
  Future<void> clear() async {
    if (_folder.existsSync()) _folder.deleteSync(recursive: true);
  }

  bool get empty => !_folder.existsSync() || _folder.listSync().isEmpty;
}

String sumOf(List<int> bytes) => (Sha256()..add(bytes)).hex();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final package = utf8.encode('a new Vonky, ' * 9000);
  late Directory root;
  late FakeStep step;
  setUp(() {
    root = Directory.systemTemp.createTempSync('vonky-update');
    step = FakeStep(root);
  });
  tearDown(() => root.deleteSync(recursive: true));

  Release release(String? sha, {String url = 'https://x.test/Vonky.apk'}) =>
      (version: '9.0.0', url: Uri.parse(url), notes: '', sha256: sha);

  SelfUpdate updater({int status = 200, List<String>? asked}) => SelfUpdate(
    MockClient((request) async {
      asked?.add(request.url.toString());
      return http.Response.bytes(status == 200 ? package : const [], status);
    }),
    step: step,
  );

  test('the fingerprint matches the standard and the Mac own tool', () async {
    expect(
      sumOf(utf8.encode('abc')),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(
      sumOf(const []),
      'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    );
    // Every length around the edges of a block.
    final file = File('${root.path}/any');
    for (final length in [55, 56, 63, 64, 65, 119, 120, 70001]) {
      file.writeAsBytesSync(
        Uint8List.fromList([for (var i = 0; i < length; i++) i * 7 % 256]),
      );
      final tool = await Process.run('/usr/bin/shasum', [
        '-a',
        '256',
        file.path,
      ]);
      final theirs = (tool.stdout as String).split(' ').first;
      expect(sha256OfFile(file.path), theirs, reason: '$length bytes');
    }
  }, testOn: 'mac-os');

  test('a phone updates itself only when the release has a fingerprint', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect(SelfUpdate.can(release('a' * 64)), isTrue);
    expect(SelfUpdate.can(release(null)), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(SelfUpdate.can(release('a' * 64)), isFalse);
  });

  test('a package that matches is handed over once', () async {
    final update = updater();
    await update.run(release(sumOf(package)));
    expect(update.stage.value, UpdateStage.ready);
    expect(update.progress.value, 1);
    expect(step.handed.single, package);
  });

  test('a package with the wrong fingerprint is never handed over', () async {
    final update = updater();
    await update.run(release('0' * 64));
    expect(update.stage.value, UpdateStage.failed);
    expect(step.handed, isEmpty);
    expect(step.empty, isTrue, reason: 'the file is gone');
  });

  test('a download that fails leaves no file and installs nothing', () async {
    final update = updater(status: 404);
    await update.run(release(sumOf(package)));
    expect(update.stage.value, UpdateStage.failed);
    expect(step.handed, isEmpty);
    expect(step.empty, isTrue);
  });

  test('only a web link is downloaded', () async {
    final asked = <String>[];
    final update = updater(asked: asked);
    await update.run(release(sumOf(package), url: 'file:///etc/passwd'));
    expect(update.stage.value, UpdateStage.failed);
    expect(asked, isEmpty);
    expect(step.handed, isEmpty);
  });

  test(
    'after allowing installs, a second tap does not download again',
    () async {
      final update = updater();
      step.answer = Installed.allow;
      await update.run(release(sumOf(package)));
      expect(update.stage.value, UpdateStage.allow);
      step.answer = Installed.ready;
      await update.run(release(sumOf(package)));
      expect(update.stage.value, UpdateStage.ready);
      expect(step.downloads, 1);
      expect(step.handed, hasLength(2));
      // The installer was closed: tapping again opens it again.
      await update.run(release(sumOf(package)));
      expect(step.handed, hasLength(3));
    },
  );

  test('where finishing needs the app closed, a second tap waits', () async {
    step.again = false;
    final update = updater();
    await update.run(release(sumOf(package)));
    await update.run(release(sumOf(package)));
    expect(step.handed, hasLength(1));
  });

  test('an Android phone asks for the package that fits its chip', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const phone = MethodChannel('vonky/update');
    messenger.setMockMethodCallHandler(
      phone,
      (call) async => call.method == 'abi' ? 'armeabi-v7a' : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(phone, null));
    final asked = <Uri>[];
    final updates = Updates(
      Account(
        Prefs(LocalDb.inMemory()),
        base: Uri.parse('https://vonky.test'),
        client: MockClient((request) async {
          asked.add(request.url);
          return http.Response(
            jsonEncode({
              'ok': true,
              'version': '99.0.0',
              'url': '/releases/file/Vonky-android-armeabi-v7a-99.0.0.apk',
              'sha256': 'c' * 64,
            }),
            200,
          );
        }),
      ),
    );
    await updates.check();
    expect(asked.single.path, '/releases/latest');
    expect(asked.single.queryParameters, {
      'platform': 'android',
      'abi': 'armeabi-v7a',
    });
    expect(updates.available.value?.sha256, 'c' * 64);
  });
}
