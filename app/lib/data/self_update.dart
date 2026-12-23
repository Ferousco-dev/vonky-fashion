import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'mac_install.dart';
import 'updates.dart';

enum UpdateStage { idle, working, ready, failed }

/// Downloads a newer Vonky and installs it without leaving the app.
class SelfUpdate {
  SelfUpdate(this.client);

  final http.Client client;
  final stage = ValueNotifier(UpdateStage.idle);

  /// How much has come down, from 0 to 1.
  final progress = ValueNotifier(0.0);

  /// True when this device can install [release] by itself.
  static bool can(Release release) =>
      !kIsWeb && release.sha256 != null && MacInstall.running != null;

  Future<void> run(Release release) async {
    final app = MacInstall.running;
    final sha = release.sha256;
    final now = stage.value;
    if (app == null || sha == null) return;
    if (now == UpdateStage.working || now == UpdateStage.ready) return;
    stage.value = UpdateStage.working;
    progress.value = 0;
    final work = MacInstall.workFolder(app);
    try {
      final zip = File(p.join(work.path, 'package.zip'));
      await _download(release.url, zip);
      final fresh = await MacInstall.unpack(zip, sha, work);
      zip.deleteSync();
      await MacInstall.swapOnClose(
        app: app,
        fresh: fresh,
        work: work,
        appPid: pid,
      );
      stage.value = UpdateStage.ready;
    } catch (_) {
      // Offline, a broken download or the wrong package: nothing changed.
      try {
        work.deleteSync(recursive: true);
      } on FileSystemException {
        // Left behind; the next try makes its own folder.
      }
      stage.value = UpdateStage.failed;
    }
  }

  Future<void> _download(Uri from, File to) async {
    final reply = await client
        .send(http.Request('GET', from))
        .timeout(const Duration(seconds: 30));
    if (reply.statusCode != 200) throw const HttpException('no package');
    final total = reply.contentLength ?? 0;
    var got = 0;
    final sink = to.openWrite();
    try {
      await for (final part in reply.stream.timeout(
        const Duration(seconds: 60),
      )) {
        sink.add(part);
        got += part.length;
        if (total > 0) progress.value = (got / total).clamp(0, 1).toDouble();
      }
    } finally {
      await sink.close();
    }
  }
}
