import 'dart:async';

import '../data/account.dart';
import '../data/photo_files.dart';
import '../data/profile_api.dart';

/// Keeps your name and picture the same on every device you sign in to.
/// A change made here goes up; otherwise what the account has comes down.
class ProfileSync {
  ProfileSync(this.account, this.files);

  final Account account;
  final PhotoFiles files;
  bool _busy = false;

  static const _dirty = 'profile.dirty';

  /// Call after the name or picture is changed on this device.
  void changed() {
    account.prefs.write(_dirty, '1');
    unawaited(run());
  }

  Future<void> run() async {
    final me = account.me;
    if (me == null || _busy) return;
    _busy = true;
    try {
      final prefs = account.prefs;
      final mine = prefs.photoId;
      // A picture set before accounts kept one still has to go up.
      final unsent = me.photoId == null && mine != null && files.has(mine);
      if (prefs.read(_dirty) == '1' || unsent) {
        if (mine != null && mine != me.photoId) {
          final bytes = await files.read(mine);
          if (bytes == null) return;
          final sent = await account.putFace(mine, bytes);
          if (!sent) return;
        }
        final name = prefs.name.isEmpty ? me.name : prefs.name;
        if (await account.saveProfile(name, mine) == null) prefs.remove(_dirty);
        return;
      }
      if (me.name.isNotEmpty && me.name != prefs.name) prefs.setName(me.name);
      final theirs = me.photoId;
      if (theirs == null || (theirs == mine && files.has(theirs))) return;
      final bytes = await account.getFace(theirs);
      if (bytes == null) return;
      files.save(theirs, bytes);
      final before = prefs.setPhoto(theirs);
      if (before != null && before != theirs) files.remove(before);
    } finally {
      _busy = false;
    }
  }
}
