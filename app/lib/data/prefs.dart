import 'package:flutter/foundation.dart';
import 'package:sqlite3/common.dart';

/// Your profile and settings, kept on this device.
class Prefs {
  Prefs(this.db);

  final CommonDatabase db;

  /// Goes up whenever something here is changed.
  final changed = ValueNotifier(0);

  static const nameLimit = 60;

  String get name => _read('profile.name') ?? '';

  /// The id of your photo among the photo files, if set.
  String? get photoId => _read('profile.photo');

  bool get reduceMotion => _read('motion.reduce') == '1';

  /// 'auto' follows the phone; 'light' and 'dark' stay put.
  static const themes = ['auto', 'light', 'dark'];

  String get theme {
    final saved = _read('theme');
    return themes.contains(saved) ? saved! : 'auto';
  }

  /// Anything that is not one of [themes] is ignored.
  set theme(String choice) {
    if (themes.contains(choice)) _write('theme', choice);
  }

  /// Whether the app is dark, given whether the phone is.
  bool darkWhen({required bool phoneDark}) =>
      theme == 'dark' || (theme == 'auto' && phoneDark);

  /// Tidies the name and saves it. An empty name is not saved; false then.
  bool setName(String name) {
    final tidy = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (tidy.isEmpty) return false;
    final cut = tidy.length > nameLimit ? tidy.substring(0, nameLimit) : tidy;
    _write('profile.name', cut.trim());
    return true;
  }

  /// Saves the new picture's id and gives back the one it replaced.
  String? setPhoto(String id) => _swap('profile.photo', id);

  set reduceMotion(bool on) => _write('motion.reduce', on ? '1' : '0');

  /// Other parts of the app keep small things here too.
  String? read(String key) => _read(key);
  void write(String key, String value) => _write(key, value);

  void remove(String key) {
    db.execute('DELETE FROM meta WHERE key = ?', [key]);
    changed.value++;
  }

  /// Forgets who you are, for when you log out. Settings stay.
  /// Gives back the picture ids so their files can be deleted.
  List<String> clearProfile() {
    // A cover from an older version of the app is cleared too.
    final pictures = [?photoId, ?_read('profile.cover')];
    for (final key in [
      'profile.name',
      'profile.photo',
      'profile.cover',
      'profile.dirty',
    ]) {
      db.execute('DELETE FROM meta WHERE key = ?', [key]);
    }
    changed.value++;
    return pictures;
  }

  String? _swap(String key, String id) {
    final before = _read(key);
    _write(key, id);
    return before;
  }

  String? _read(String key) {
    final rows = db.select('SELECT value FROM meta WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void _write(String key, String value) {
    db.execute(
      'INSERT INTO meta (key, value) VALUES (?, ?) '
      'ON CONFLICT (key) DO UPDATE SET value = excluded.value',
      [key, value],
    );
    changed.value++;
  }
}
