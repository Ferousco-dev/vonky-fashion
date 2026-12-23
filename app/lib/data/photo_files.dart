import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Photos kept on this device. A phone or computer keeps one file per
/// photo; a browser keeps them in its own storage.
abstract class PhotoFiles {
  /// Goes up when a photo lands on the device, so tiles can show it.
  final arrived = ValueNotifier(0);

  /// Only ids we made are accepted, so a bad id from outside can never
  /// point at something else.
  static final idShape = RegExp(r'^[0-9a-fA-F-]{36}$');

  bool has(String id);

  /// Deletes a photo nothing points at any more.
  void remove(String id);

  void save(String id, Uint8List bytes);

  /// The photo's bytes, or null when it is not here.
  Future<Uint8List?> read(String id);

  /// The photo, ready to draw.
  ImageProvider image(String id) => StoredPhoto(this, id);
}

/// Draws a photo by reading it from [files] when it is first needed.
class StoredPhoto extends ImageProvider<StoredPhoto> {
  const StoredPhoto(this.files, this.id);

  final PhotoFiles files;
  final String id;

  @override
  Future<StoredPhoto> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    StoredPhoto key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final bytes = await files.read(id);
    if (bytes == null) throw StateError('photo not here');
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is StoredPhoto && other.id == id && other.files == files;

  @override
  int get hashCode => id.hashCode;
}
