import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'op.dart';

/// The server could not be reached or did not accept the request.
class ApiProblem implements Exception {
  const ApiProblem(this.code);
  final String code;
}

class PullPage {
  const PullPage(this.ops, this.next, this.more);
  final List<Op> ops;
  final int next;
  final bool more;
}

/// What the sync needs from a server. The real one talks to the Worker.
abstract interface class SyncApi {
  /// Sends changes. Returns each change's place in the server ledger.
  Future<Map<String, int>> push(String deviceId, List<Op> ops);

  Future<PullPage> pull(int after);

  Future<void> putPhoto(String id, Uint8List bytes);

  /// Null when the server does not have this photo yet.
  Future<Uint8List?> getPhoto(String id);
}

/// The picture type, read from its first bytes.
String photoType(Uint8List b) {
  if (b.length > 3 && b[0] == 0x89 && b[1] == 0x50) return 'image/png';
  if (b.length > 11 && String.fromCharCodes(b.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }
  if (b.length > 11 && String.fromCharCodes(b.sublist(4, 8)) == 'ftyp') {
    return 'image/heic';
  }
  return 'image/jpeg';
}

class HttpSyncApi implements SyncApi {
  HttpSyncApi({required this.base, required this.token, http.Client? client})
    : _client = client ?? http.Client();

  final Uri base;
  final String token;
  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  Map<String, String> get _headers => {'authorization': 'Bearer $token'};

  @override
  Future<Map<String, int>> push(String deviceId, List<Op> ops) async {
    final body = await _send(
      () => _client.post(
        base.resolve('/sync/push'),
        headers: {..._headers, 'content-type': 'application/json'},
        body: jsonEncode({
          'device_id': deviceId,
          'ops': [for (final op in ops) op.toPush()],
        }),
      ),
    );
    return {
      for (final r in (body['results']! as List).cast<Map<String, Object?>>())
        // -1 marks a change the server refused.
        r['op_id']! as String: r['status'] == 'refused' ? -1 : r['seq']! as int,
    };
  }

  @override
  Future<PullPage> pull(int after) async {
    final body = await _send(
      () => _client.get(
        base.resolve('/sync/pull?after=$after&limit=500'),
        headers: _headers,
      ),
    );
    return PullPage(
      [
        for (final o in (body['ops']! as List).cast<Map<String, Object?>>())
          Op.fromPull(o),
      ],
      body['next']! as int,
      body['more']! as bool,
    );
  }

  @override
  Future<void> putPhoto(String id, Uint8List bytes) => _send(
    () => _client.put(
      base.resolve('/photos/$id'),
      headers: {..._headers, 'content-type': photoType(bytes)},
      body: bytes,
    ),
  );

  @override
  Future<Uint8List?> getPhoto(String id) async {
    final http.Response response;
    try {
      response = await _client
          .get(base.resolve('/photos/$id'), headers: _headers)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiProblem('offline');
    }
    if (response.statusCode == 404) return null;
    if (response.statusCode == 401) throw const ApiProblem('signed_out');
    if (response.statusCode != 200) throw const ApiProblem('server_error');
    return response.bodyBytes;
  }

  Future<Map<String, Object?>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } catch (_) {
      throw const ApiProblem('offline');
    }
    final Object? body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw const ApiProblem('server_error');
    }
    if (body is! Map<String, Object?>) throw const ApiProblem('server_error');
    if (response.statusCode != 200 || body['ok'] != true) {
      throw ApiProblem(body['error'] as String? ?? 'server_error');
    }
    return body;
  }
}
