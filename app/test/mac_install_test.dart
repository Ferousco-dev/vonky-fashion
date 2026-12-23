import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vonky_measure/data/mac_install.dart';

String plist(String id) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<plist version="1.0"><dict><key>CFBundleIdentifier</key>'
    '<string>$id</string></dict></plist>';

/// A pretend app named Vonky.app in [folder], marked with [mark].
Directory fakeApp(
  Directory folder,
  String mark, {
  String id = MacInstall.bundleId,
}) {
  final app = Directory(p.join(folder.path, 'Vonky.app', 'Contents'))
    ..createSync(recursive: true);
  File(p.join(app.path, 'Info.plist')).writeAsStringSync(plist(id));
  File(p.join(app.path, 'mark')).writeAsStringSync(mark);
  return app.parent;
}

Future<(File, String)> zipOf(Directory app, Directory into) async {
  final zip = File(p.join(into.path, 'package.zip'));
  await Process.run('/usr/bin/ditto', [
    '-c',
    '-k',
    '--keepParent',
    app.path,
    zip.path,
  ]);
  final sum = await Process.run('/usr/bin/shasum', ['-a', '256', zip.path]);
  return (zip, (sum.stdout as String).split(' ').first);
}

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('vonky-install'));
  tearDown(() => root.deleteSync(recursive: true));
  String mark(Directory app) =>
      File(p.join(app.path, 'Contents', 'mark')).readAsStringSync();

  test(
    'the new app takes the old one\'s place only after it closes',
    () async {
      final app = fakeApp(
        Directory(p.join(root.path, 'apps'))..createSync(),
        'old',
      );
      final made = fakeApp(
        Directory(p.join(root.path, 'made'))..createSync(),
        'new',
      );
      final work = Directory(p.join(app.parent.path, '.work'))..createSync();
      final (zip, sha) = await zipOf(made, work);
      final fresh = await MacInstall.unpack(zip, sha, work);
      final running = await Process.start('/bin/sleep', ['2']);
      await MacInstall.swapOnClose(
        app: app,
        fresh: fresh,
        work: work,
        appPid: running.pid,
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
      expect(mark(app), 'old', reason: 'still open, so nothing moved');
      await running.exitCode;
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(mark(app), 'new');
      expect(work.existsSync(), isFalse);
    },
    skip: !Platform.isMacOS,
  );

  test(
    'a package with the wrong fingerprint or another app is refused',
    () async {
      final work = Directory(p.join(root.path, 'work'))..createSync();
      final good = fakeApp(
        Directory(p.join(root.path, 'a'))..createSync(),
        'new',
      );
      final (zip, sha) = await zipOf(good, work);
      final wrong = sha.replaceRange(0, 1, sha[0] == '0' ? '1' : '0');
      await expectLater(
        MacInstall.unpack(zip, wrong, work),
        throwsFormatException,
      );
      final other = fakeApp(
        Directory(p.join(root.path, 'b'))..createSync(),
        'x',
        id: 'com.evil.app',
      );
      final otherWork = Directory(p.join(root.path, 'work2'))..createSync();
      final (zip2, sha2) = await zipOf(other, otherWork);
      await expectLater(
        MacInstall.unpack(zip2, sha2, otherWork),
        throwsFormatException,
      );
    },
    skip: !Platform.isMacOS,
  );
}
