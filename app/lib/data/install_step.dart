import 'dart:io';

import 'package:flutter/foundation.dart';

import 'android_install.dart';
import 'mac_install.dart';

/// What came of handing a package over: [ready] to finish, or the person
/// must first [allow] Vonky to install apps in the phone's settings.
enum Installed { ready, allow }

/// What one kind of device does with a downloaded, checked package. The
/// download, its progress and the stages are the same everywhere.
abstract class InstallStep {
  /// The name the download is saved under.
  String get fileName;

  /// True when tapping again should hand the same package over again.
  bool get again;

  /// An empty folder to download into.
  Future<Directory> folder();

  /// Hands [package] over. Throws when it is not the published one.
  Future<Installed> install(File package, String sha256);

  /// Removes whatever an earlier try left behind.
  Future<void> clear();

  /// This device's step, or null when it cannot update by itself.
  static InstallStep? here() {
    if (kIsWeb) return null;
    if (defaultTargetPlatform == TargetPlatform.android) return AndroidStep();
    final app = MacInstall.running;
    return app == null ? null : MacStep(app);
  }
}
