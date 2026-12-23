import 'package:flutter/foundation.dart';

import 'account.dart';
import 'api.dart';

/// Keeping your own name and picture on your account.
extension ProfileApi on Account {
  Map<String, String> get _auth => {'authorization': 'Bearer $token'};

  /// Null when it worked, else a sentence to show.
  Future<String?> saveProfile(String name, String? photoId) async =>
      (await ask('PATCH', '/me', {'name': name, 'photo_id': photoId})).$1;

  /// Sends your picture. False when it could not be sent.
  Future<bool> putFace(String id, Uint8List bytes) async {
    try {
      final reply = await client
          .put(
            base.resolve('/me/photo/$id'),
            headers: {..._auth, 'content-type': photoType(bytes)},
            body: bytes,
          )
          .timeout(const Duration(seconds: 40));
      return reply.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Your picture, or null when it could not be fetched.
  Future<Uint8List?> getFace(String id) async {
    try {
      final reply = await client
          .get(base.resolve('/me/photo/$id'), headers: _auth)
          .timeout(const Duration(seconds: 40));
      return reply.statusCode == 200 ? reply.bodyBytes : null;
    } catch (_) {
      return null;
    }
  }
}
