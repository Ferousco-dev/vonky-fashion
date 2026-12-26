import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/app_version.dart';
import 'account.dart';
import 'android_install.dart';
import 'self_update.dart';

/// A newer version of the app, and the page or package to get it from.
/// [sha256] is the package's fingerprint; without one the app will not
/// install it by itself.
typedef Release = ({String version, Uri url, String notes, String? sha256});

/// True when [theirs] is a later version than [mine]: 1.10.0 beats 1.9.3.
bool newer(String theirs, String mine) {
  List<int> parts(String v) => [
    for (final part in v.split('+').first.split('.')) int.tryParse(part) ?? 0,
  ];
  final a = parts(theirs);
  final b = parts(mine);
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

final _hex = RegExp(r'^[0-9a-f]{64}$');

/// Asks the server now and then whether a newer version is out.
class Updates {
  Updates(this.account, {this.mine = appVersion});

  final Account account;
  final String mine;

  /// The newer version, or null when this one is the newest.
  final available = ValueNotifier<Release?>(null);

  /// Installs it inside the app, where the device allows that.
  late final install = SelfUpdate(account.client);
  Timer? _again;

  /// Checks now, and again every six hours while the app stays open.
  void start() {
    // A browser always loads the newest version by itself.
    if (kIsWeb) return;
    unawaited(install.tidy());
    unawaited(check());
    _again ??= Timer.periodic(const Duration(hours: 6), (_) => check());
  }

  void dispose() => _again?.cancel();

  Future<void> check() async {
    try {
      final platform = defaultTargetPlatform.name.toLowerCase();
      // An Android phone says which chip it has, to get the package that fits.
      final chip = defaultTargetPlatform == TargetPlatform.android
          ? await AndroidStep.chip()
          : null;
      final reply = await account.client
          .get(
            account.base.replace(
              path: '/releases/latest',
              queryParameters: {'platform': platform, 'abi': ?chip},
            ),
          )
          .timeout(const Duration(seconds: 20));
      if (reply.statusCode != 200) return;
      available.value = read(
        jsonDecode(reply.body),
        mine: mine,
        base: account.base,
      );
    } catch (_) {
      // Offline, or an answer we cannot read: ask again later.
    }
  }

  /// The release in a server reply, if it is newer and its link is a web
  /// link. Anything else is no update.
  static Release? read(Object? reply, {required String mine, Uri? base}) {
    if (reply is! Map) return null;
    final version = reply['version'];
    final link = reply['url'];
    if (version is! String || link is! String || link.isEmpty) return null;
    if (!newer(version, mine)) return null;
    // A path means "on this same server".
    final there = Uri.tryParse(link);
    if (there == null) return null;
    final url = base == null ? there : base.resolveUri(there);
    if (url.scheme != 'https' && url.scheme != 'http') return null;
    final sha = reply['sha256'];
    return (
      version: version,
      url: url,
      notes: reply['notes'] as String? ?? '',
      sha256: sha is String && _hex.hasMatch(sha) ? sha : null,
    );
  }
}
