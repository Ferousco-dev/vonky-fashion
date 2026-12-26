import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/account.dart';
import '../data/api.dart';
import '../data/ledger.dart';
import '../data/ledger_reset.dart';
import '../data/photo_files.dart';
import '../data/photo_sync.dart';
import '../data/sync.dart';
import '../data/updates.dart';
import 'profile_sync.dart';
import 'sync_runner.dart';

/// Ties the account to the work on this device: starts the sync when you
/// are in a shop, stops it when you are not, and clears the device when
/// you log out.
class Session {
  Session({required this.account, required this.ledger, required this.files}) {
    account.changed.addListener(_follow);
    _follow();
  }

  final Account account;
  final Ledger ledger;
  final PhotoFiles files;

  /// Your name and picture, kept the same on every device.
  late final profile = ProfileSync(account, files);

  /// Whether a newer version of the app is out.
  late final updates = Updates(account);

  /// The running sync, or null while signed out or not in a shop.
  final runner = ValueNotifier<SyncRunner?>(null);
  String? _runningFor;

  /// A sentence to show the person, such as a change that was refused.
  final notice = ValueNotifier<String?>(null);
  static const notAllowed = 'Not allowed in this team. Undone.';

  void _follow() {
    final token = account.token;
    final me = account.me;
    final shop = me?.shopId;
    final prefs = account.prefs;
    final bound = prefs.read('shop.id');
    if (token != null) unawaited(profile.run());
    if (token == null || shop == null) {
      // Taken out of the team: its work leaves this phone.
      if (token != null && bound != null) {
        _clear();
        prefs.remove('shop.id');
      }
      return _stop();
    }
    // What you may see changed: read the team's work again.
    if (bound == shop && prefs.read('shop.perms') != me!.permKey) {
      if (prefs.read('shop.perms') != null) ledger.resync();
      prefs.write('shop.perms', me.permKey);
      if (_runningFor == token + shop) unawaited(runner.value?.now());
    }
    if (_runningFor == token + shop) return;
    _stop();
    // Once: a phone an older version left empty reads its team's work again.
    if (bound == shop && prefs.read('fix.reread') == null) ledger.resync();
    prefs.write('fix.reread', '1');
    if (bound == null) {
      // Work done before joining goes up to the shop.
      ledger.sendAllAgain();
    } else if (bound != shop) {
      // Another shop's work must never mix into this one.
      _clear();
    }
    if (bound != shop) {
      prefs
        ..write('shop.id', shop)
        ..write('shop.perms', me!.permKey);
    }
    if (prefs.name.isEmpty) prefs.setName(me!.name);
    final api = HttpSyncApi(
      base: account.base,
      token: token,
      client: account.client,
    );
    final sync = Sync(ledger, api, photos: PhotoSync(ledger, files, api));
    final made = SyncRunner(sync);
    sync.refused.addListener(() => notice.value = notAllowed);
    made.state.addListener(() {
      if (made.state.value == SyncState.signedOut) account.forget();
      // Each sync also checks whether your team or permissions changed.
      if (made.state.value == SyncState.working) unawaited(account.refresh());
    });
    _runningFor = token + shop;
    runner.value = made;
    // Picks up a shop name changed on another device.
    unawaited(account.refresh());
  }

  /// Reads everything again now: the team's work, what you may do, and
  /// whether a newer app is out. For a drag down on a phone.
  Future<void> refresh() => Future.wait<void>([
    runner.value?.now() ?? Future.value(),
    account.refresh(),
    // A browser always loads the newest version by itself.
    if (!kIsWeb) updates.check(),
  ]);

  void dispose() {
    account.changed.removeListener(_follow);
    updates.dispose();
    _stop();
  }

  void _stop() {
    runner.value?.dispose();
    runner.value = null;
    _runningFor = null;
  }

  void _clear() {
    for (final id in ledger.wipe()) {
      files.remove(id);
    }
  }

  /// Ends the session on the server, then removes this shop's work and
  /// your profile from the device. Null when done, or a sentence to show.
  Future<String?> logOut() async {
    final problem = await account.signOut();
    if (problem != null) return problem;
    _stop();
    _clear();
    final prefs = account.prefs;
    for (final id in prefs.clearProfile()) {
      files.remove(id);
    }
    prefs.remove('shop.id');
    return null;
  }
}
