import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'photo_files.dart';

/// Photos as files in one folder, one file per photo.
class DiskPhotos extends PhotoFiles {
  DiskPhotos(this.folder) {
    folder.createSync(recursive: true);
  }

  final Directory folder;

  /// The file for a photo.
  File of(String id) {
    if (!PhotoFiles.idShape.hasMatch(id)) throw ArgumentError('not a photo id');
    return File('${folder.path}/$id');
  }

  @override
  bool has(String id) => PhotoFiles.idShape.hasMatch(id) && of(id).existsSync();

  @override
  void remove(String id) {
    if (has(id)) of(id).deleteSync();
  }

  @override
  void save(String id, Uint8List bytes) {
    // Written under another name first, so a half-written photo never shows.
    final part = File('${of(id).path}.part')
      ..writeAsBytesSync(bytes, flush: true);
    part.renameSync(of(id).path);
    arrived.value++;
  }

  @override
  Future<Uint8List?> read(String id) async =>
      has(id) ? of(id).readAsBytes() : null;

  @override
  ImageProvider image(String id) => FileImage(of(id));
}
