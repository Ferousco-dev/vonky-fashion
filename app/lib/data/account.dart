import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'me.dart';
import 'prefs.dart';

export 'me.dart';

/// Signing in and out, and starting or joining a shop. Every call gives
/// back null when it worked, or a plain sentence to show when it did not.
class Account {
  Account(this.prefs, {required this.base, http.Client? client})
    : client = client ?? http.Client();

  final Prefs prefs;
  final Uri base;
  final http.Client client;

  /// Goes up when you sign in or out, or your shop changes.
  final changed = ValueNotifier(0);

  static const offline = 'You are offline. Connect and try again.';
  static const _broken = 'Something went wrong. Try again in a moment.';

  String? get token => prefs.read('auth.token');
  bool get signedIn => token != null;

  Me? get me {
    final saved = prefs.read('auth.me');
    if (saved == null || !signedIn) return null;
    return Me.fromJson(jsonDecode(saved) as Map<String, Object?>);
  }

  Future<String?> signUp(String name, String email, String password) => _call(
    'POST',
    '/auth/signup',
    {'name': name, 'email': email, 'password': password},
  );

  Future<String?> signIn(String email, String password) =>
      _call('POST', '/auth/signin', {'email': email, 'password': password});

  Future<String?> forgot(String email) =>
      _call('POST', '/auth/forgot', {'email': email});

  Future<String?> reset(String email, String code, String password) => _call(
    'POST',
    '/auth/reset',
    {'email': email, 'code': code, 'password': password},
  );

  Future<String?> startShop(String name) =>
      _call('POST', '/shops', {'name': name});

  Future<String?> joinShop(String code) =>
      _call('POST', '/shops/join', {'code': code});

  Future<String?> renameShop(String name) =>
      _call('PATCH', '/shop', {'name': name});

  /// Reads your details again, so a new shop name shows on every device.
  Future<String?> refresh() => _call('GET', '/me', null);

  /// Ends the session on the server, then forgets it here. It stays
  /// signed in when the server cannot be reached, so access always ends.
  Future<String?> signOut() async {
    final problem = await _call('POST', '/auth/signout', null);
    if (problem != null && signedIn) return problem;
    forget();
    return null;
  }

  /// Forgets the session on this device only.
  void forget() {
    if (!signedIn) return;
    prefs
      ..remove('auth.token')
      ..remove('auth.me');
    changed.value++;
  }

  Future<String?> _call(String method, String path, Object? body) async =>
      (await ask(method, path, body)).$1;

  /// Like the calls above, and also gives the server's whole reply.
  Future<(String?, Map<String, Object?>?)> ask(
    String method,
    String path,
    Object? body,
  ) async {
    final http.Response response;
    try {
      final request = http.Request(method, base.resolve(path))
        ..headers['content-type'] = 'application/json';
      if (token != null) request.headers['authorization'] = 'Bearer $token';
      if (body != null) request.body = jsonEncode(body);
      response = await http.Response.fromStream(
        await client.send(request).timeout(const Duration(seconds: 20)),
      );
    } catch (_) {
      return (offline, null);
    }
    final Object? reply;
    try {
      reply = jsonDecode(response.body);
    } catch (_) {
      return (_broken, null);
    }
    if (reply is! Map<String, Object?>) return (_broken, null);
    if (reply['ok'] != true) {
      // The server ended this session: go back to signing in.
      if (reply['error'] == 'signed_out') forget();
      return (reply['message'] as String? ?? _broken, null);
    }
    if (reply['token'] case final String fresh) {
      prefs.write('auth.token', fresh);
    }
    if (reply['user'] != null && signedIn) {
      prefs.write(
        'auth.me',
        jsonEncode({
          'user': reply['user'],
          'shop': reply['shop'],
          'teams': reply['teams'],
        }),
      );
      changed.value++;
    }
    return (null, reply);
  }
}
