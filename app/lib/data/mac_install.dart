import 'dart:io';

import 'package:path/path.dart' as p;

import 'install_step.dart';

/// Puts a downloaded Vonky in place of the one that is running. Nothing is
/// swapped until the running app has closed, and nothing at all unless the
/// package is exactly the one the server described.
abstract final class MacInstall {
  static const bundleId = 'com.vonky.vonkyMeasure';

  /// The running Vonky.app, or null when it cannot be replaced (not a Mac,
  /// not run from an app, or its folder cannot be written to).
  static Directory? get running {
    if (!Platform.isMacOS) return null;
    final app = Directory(
      p.dirname(p.dirname(p.dirname(Platform.resolvedExecutable))),
    );
    if (!app.path.endsWith('.app')) return null;
    final probe = File(p.join(app.parent.path, '.vonky-$pid'));
    try {
      probe
        ..writeAsStringSync('')
        ..deleteSync();
      return app;
    } on FileSystemException {
      return null;
    }
  }

  /// A fresh hidden folder beside the app, so the swap is one quick rename.
  static Directory workFolder(Directory app) =>
      Directory(p.join(app.parent.path, '.vonky-update-$pid'))..createSync();

  static Future<String> _out(String tool, List<String> args) async {
    final done = await Process.run(tool, args);
    if (done.exitCode != 0) throw const FormatException('tool failed');
    return (done.stdout as String).trim();
  }

  /// Checks [zip], unpacks it into [work] and gives back the new app.
  /// Throws when the fingerprint is wrong or it is not Vonky inside.
  static Future<Directory> unpack(
    File zip,
    String sha256,
    Directory work,
  ) async {
    final sum = await _out('/usr/bin/shasum', ['-a', '256', zip.path]);
    if (sum.split(' ').first != sha256) {
      throw const FormatException('fingerprint');
    }
    final out = Directory(p.join(work.path, 'new'))..createSync();
    await _out('/usr/bin/ditto', ['-x', '-k', zip.path, out.path]);
    final apps = out.listSync().whereType<Directory>().where(
      (d) => d.path.endsWith('.app'),
    );
    if (apps.length != 1) throw const FormatException('not one app');
    final id = await _out('/usr/bin/plutil', [
      '-extract',
      'CFBundleIdentifier',
      'raw',
      p.join(apps.single.path, 'Contents', 'Info.plist'),
    ]);
    if (id != bundleId) throw const FormatException('not vonky');
    return apps.single;
  }

  // Waits for the app to close, swaps, and puts the old one back if the
  // swap fails. Paths arrive as arguments, never inside the script text.
  static const _script = r'''
while kill -0 "$1" 2>/dev/null; do sleep 0.3; done
if mv "$2" "$4/old"; then mv "$3" "$2" || mv "$4/old" "$2"; fi
rm -rf "$4"
''';

  /// Leaves a small helper waiting for [appPid] to close; it then swaps
  /// [fresh] in for [app] and clears [work].
  static Future<void> swapOnClose({
    required Directory app,
    required Directory fresh,
    required Directory work,
    required int appPid,
  }) => Process.start('/bin/sh', [
    '-c',
    _script,
    'sh',
    '$appPid',
    app.path,
    fresh.path,
    work.path,
  ], mode: ProcessStartMode.detached);
}

/// The Mac's step: unpack beside the running app, swap once it has closed.
class MacStep implements InstallStep {
  MacStep(this.app);

  final Directory app;
  Directory? _work;

  @override
  String get fileName => 'package.zip';

  @override
  bool get again => false;

  @override
  Future<Directory> folder() async => _work = MacInstall.workFolder(app);

  @override
  Future<Installed> install(File package, String sha256) async {
    final work = package.parent;
    final fresh = await MacInstall.unpack(package, sha256, work);
    package.deleteSync();
    await MacInstall.swapOnClose(
      app: app,
      fresh: fresh,
      work: work,
      appPid: pid,
    );
    return Installed.ready;
  }

  @override
  Future<void> clear() async {
    final work = _work;
    _work = null;
    if (work != null && work.existsSync()) work.deleteSync(recursive: true);
  }
}
