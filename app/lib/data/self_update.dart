import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'install_step.dart';
import 'sha256.dart';
import 'updates.dart';

/// [allow]: the phone must first be told that Vonky may install apps.
enum UpdateStage { idle, working, ready, allow, failed }

/// Downloads a newer Vonky, checks it, and hands it to this device's own
/// install step, without leaving the app.
class SelfUpdate {
  SelfUpdate(this.client, {InstallStep? step}) : _given = step;

  final http.Client client;
  final InstallStep? _given;
  late final InstallStep? _step = _given ?? InstallStep.here();
  final stage = ValueNotifier(UpdateStage.idle);

  /// How much has come down, from 0 to 1.
  final progress = ValueNotifier(0.0);

  /// A checked package waiting for the person, and the fingerprint it has.
  File? _kept;
  String? _keptSum;

  /// True when this device can install [release] by itself.
  static bool can(Release release) =>
      release.sha256 != null && InstallStep.here() != null;

  /// Removes packages left by an earlier run of the app.
  Future<void> tidy() async {
    if (stage.value != UpdateStage.idle) return;
    try {
      await _step?.clear();
    } catch (_) {
      // Nothing to clear, or the device will not say: try again next time.
    }
  }

  Future<void> run(Release release) async {
    final step = _step;
    final sha = release.sha256;
    final now = stage.value;
    if (step == null || sha == null || now == UpdateStage.working) return;
    if (now == UpdateStage.ready && !step.again) return;
    stage.value = UpdateStage.working;
    try {
      var package = _kept;
      if (package == null || _keptSum != sha || !package.existsSync()) {
        progress.value = 0;
        final folder = await step.folder();
        package = File(p.join(folder.path, step.fileName));
        await _download(release.url, package);
        // Never hand over a file that is not the one the server described.
        if (await compute(sha256OfFile, package.path) != sha) {
          throw const FormatException('fingerprint');
        }
      }
      final result = await step.install(package, sha);
      _kept = step.again ? package : null;
      _keptSum = sha;
      stage.value = result == Installed.allow
          ? UpdateStage.allow
          : UpdateStage.ready;
    } catch (_) {
      // Offline, a broken download or the wrong package: nothing changed.
      _kept = null;
      try {
        await step.clear();
      } catch (_) {
        // Left behind; the next try empties the folder first.
      }
      stage.value = UpdateStage.failed;
    }
  }

  Future<void> _download(Uri from, File to) async {
    if (from.scheme != 'https' && from.scheme != 'http') {
      throw const HttpException('not a web link');
    }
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
