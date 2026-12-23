import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'photo_files.dart';

/// Photos in the browser's own storage, which stays between visits.
class WebPhotos extends PhotoFiles {
  WebPhotos._(this._store, this._ids);

  final web.Cache _store;
  final Set<String> _ids;

  // Photos just saved, so they show before the browser finishes storing.
  final _fresh = <String, Uint8List>{};

  static Future<WebPhotos> open() async {
    final store = await web.window.caches.open('vonky-photos').toDart;
    final kept = (await store.keys().toDart).toDart;
    return WebPhotos._(store, {
      for (final r in kept) Uri.parse(r.url).pathSegments.last,
    });
  }

  JSString _key(String id) => '/_photo/$id'.toJS;

  @override
  bool has(String id) => PhotoFiles.idShape.hasMatch(id) && _ids.contains(id);

  @override
  void remove(String id) {
    if (!_ids.remove(id)) return;
    _fresh.remove(id);
    _store.delete(_key(id));
  }

  @override
  void save(String id, Uint8List bytes) {
    if (!PhotoFiles.idShape.hasMatch(id)) throw ArgumentError('not a photo id');
    _ids.add(id);
    _fresh[id] = bytes;
    _store
        .put(_key(id), web.Response(bytes.toJS))
        .toDart
        .then(
          (_) => _fresh.remove(id),
          // Storage is full or refused: it stays in memory for this visit.
          onError: (Object _) {},
        );
    arrived.value++;
  }

  @override
  Future<Uint8List?> read(String id) async {
    if (!has(id)) return null;
    final fresh = _fresh[id];
    if (fresh != null) return fresh;
    final kept = await _store.match(_key(id)).toDart;
    if (kept == null) return null;
    return (await kept.arrayBuffer().toDart).toDart.asUint8List();
  }
}
