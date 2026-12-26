import 'dart:io';

import 'package:flutter/services.dart';

import 'install_step.dart';

/// Hands a downloaded Vonky to Android's own installer. The phone checks
/// the fingerprint again itself, and the person taps Install to finish.
class AndroidStep implements InstallStep {
  static const _phone = MethodChannel('vonky/update');

  @override
  String get fileName => 'Vonky.apk';

  @override
  bool get again => true;

  /// The kind of chip in this phone, or null when it will not say.
  static Future<String?> chip() async {
    try {
      return await _phone.invokeMethod<String>('abi');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Directory> folder() async =>
      Directory((await _phone.invokeMethod<String>('folder'))!);

  @override
  Future<Installed> install(File package, String sha256) async {
    final said = await _phone.invokeMethod<String>('install', {
      'path': package.path,
      'sha256': sha256,
    });
    return said == 'allow' ? Installed.allow : Installed.ready;
  }

  @override
  Future<void> clear() => _phone.invokeMethod<void>('clear');
}
