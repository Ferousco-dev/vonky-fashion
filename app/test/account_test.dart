import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vonky_measure/app/session.dart';
import 'package:vonky_measure/data/account.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/prefs.dart';
import 'package:vonky_measure/data/store.dart';

/// A stand-in server. [shop] is the shop a sign-in lands in.
class Server {
  String shop = 'shop-1';
  bool down = false;
  bool ended = false;

  /// Null for the admin; a worker's permissions otherwise.
  List<String>? perms;

  /// True once the admin has taken this person out of the team.
  bool removed = false;
  final seen = <String>[];

  /// The newest version on the download page.
  String latest = '0.0.1';

  http.Client get client => MockClient((request) async {
    if (down) throw const SocketException('down');
    seen.add('${request.method} ${request.url.path}');
    Map<String, Object?> reply = {'ok': true};
    final me = {
      'user': {'id': 'u', 'name': 'Ada Obi', 'email': 'ada@example.test'},
      'shop': removed
          ? null
          : {
              'id': shop,
              'name': 'Vonky',
              'code': 'ABCDEFGH',
              'role': perms == null ? 'admin' : 'worker',
              'perms': perms ?? ['see_sizes'],
            },
      'teams': [
        {'id': shop, 'name': 'Vonky', 'role': 'worker', 'status': 'active'},
      ],
    };
    switch (request.url.path) {
      case '/auth/signin':
        final wrong = jsonDecode(request.body)['password'] != 'right-password';
        reply = wrong
            ? {'ok': false, 'error': 'wrong_login', 'message': 'Not right.'}
            : {'ok': true, 'token': 't' * 43, ...me};
      case '/me':
        reply = ended
            ? {'ok': false, 'error': 'signed_out', 'message': 'Sign in again.'}
            : {'ok': true, ...me};
      case '/releases/latest':
        reply = {'ok': true, 'version': latest, 'url': '/releases/file/a'};
      case '/sync/pull':
        reply = {'ok': true, 'ops': <Object>[], 'next': 0, 'more': false};
      case '/sync/push':
        final ops = jsonDecode(request.body)['ops'] as List;
        reply = {
          'ok': true,
          'results': [
            for (final (i, op) in ops.indexed)
              {'op_id': op['op_id'], 'seq': i + 1, 'status': 'accepted'},
          ],
        };
    }
    return http.Response(jsonEncode(reply), reply['ok'] == true ? 200 : 401);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Server server;
  late Prefs prefs;
  late Ledger ledger;
  late DiskPhotos files;
  late Account account;
  late Session session;
  // One folder for the whole file: a sync from an earlier test may still
  // be finishing when the next one starts.
  final folder = Directory.systemTemp.createTempSync('vonky_account');
  tearDownAll(() => folder.deleteSync(recursive: true));

  setUp(() {
    server = Server();
    final db = LocalDb.inMemory();
    prefs = Prefs(db);
    ledger = Ledger(db);
    files = DiskPhotos(folder);
    account = Account(
      prefs,
      base: Uri.parse('http://x'),
      client: server.client,
    );
    session = Session(account: account, ledger: ledger, files: files);
    addTearDown(session.dispose);
  });

  String addCloth() {
    final photo = Ledger.newId();
    files.save(photo, Uint8List.fromList([1, 2, 3]));
    Store(ledger).addPiece(
      clientName: 'Ada',
      ageGroup: 'Adult',
      kind: 'Cap',
      photoId: photo,
    );
    return photo;
  }

  test(
    'a wrong password shows the server sentence and signs nobody in',
    () async {
      expect(await account.signIn('ada@example.test', 'nope'), 'Not right.');
      expect(account.signedIn, isFalse);
      expect(session.runner.value, isNull);
    },
  );

  test('signing in starts the sync and fills in your name', () async {
    expect(await account.signIn('ada@example.test', 'right-password'), isNull);
    expect(account.me!.shopCode, 'ABCDEFGH');
    expect(session.runner.value, isNotNull);
    expect(prefs.name, 'Ada Obi');
  });

  test('work done before joining a shop is sent to it', () async {
    addCloth();
    ledger.markSent({for (final op in ledger.waiting()) op.opId: 1});
    expect(ledger.waitingCount, 0);
    await account.signIn('ada@example.test', 'right-password');
    expect(ledger.waitingCount, greaterThan(0));
  });

  test(
    'a drag down reads the work, your permissions and the newest app',
    () async {
      server.perms = ['see_sizes', 'see_receipts'];
      await account.signIn('ada@example.test', 'right-password');
      expect(account.me!.can('see_receipts'), isTrue);
      // The admin takes receipts away, and a new version comes out.
      server
        ..perms = ['see_sizes']
        ..latest = '99.0.0'
        ..seen.clear();
      await session.refresh();
      expect(server.seen, contains('GET /sync/pull'));
      expect(server.seen, contains('GET /me'));
      expect(server.seen, contains('GET /releases/latest'));
      expect(account.me!.can('see_receipts'), isFalse);
      expect(session.updates.available.value?.version, '99.0.0');
    },
  );

  test('logging out clears the device but keeps the theme', () async {
    await account.signIn('ada@example.test', 'right-password');
    final photo = addCloth();
    prefs.theme = 'dark';
    expect(await session.logOut(), isNull);
    expect(server.seen, contains('POST /auth/signout'));
    expect(account.signedIn, isFalse);
    expect(session.runner.value, isNull);
    expect(Store(ledger).pieces(), isEmpty);
    expect(ledger.waitingCount, 0);
    expect(files.has(photo), isFalse);
    expect(prefs.name, '');
    expect(prefs.theme, 'dark');
  });

  test('offline, logging out is refused and nothing is cleared', () async {
    await account.signIn('ada@example.test', 'right-password');
    addCloth();
    server.down = true;
    expect(await session.logOut(), Account.offline);
    expect(account.signedIn, isTrue);
    expect(Store(ledger).pieces(), hasLength(1));
  });

  test('a session the server ended sends you back to signing in', () async {
    await account.signIn('ada@example.test', 'right-password');
    server.ended = true;
    expect(await account.refresh(), 'Sign in again.');
    expect(account.signedIn, isFalse);
    expect(session.runner.value, isNull);
  });

  test('another shop never gets the last shop\'s work', () async {
    await account.signIn('ada@example.test', 'right-password');
    addCloth();
    account.forget();
    server.shop = 'shop-2';
    await account.signIn('ada@example.test', 'right-password');
    expect(Store(ledger).pieces(), isEmpty);
    expect(ledger.waitingCount, 0);
  });

  test('theme: unknown choices are ignored; automatic follows the phone', () {
    prefs.theme = 'pink';
    expect(prefs.theme, 'auto');
    expect(prefs.darkWhen(phoneDark: true), isTrue);
    expect(prefs.darkWhen(phoneDark: false), isFalse);
    prefs.theme = 'light';
    expect(prefs.darkWhen(phoneDark: true), isFalse);
    prefs.theme = 'dark';
    expect(prefs.darkWhen(phoneDark: false), isTrue);
  });

  test('a worker may do only what the admin switched on', () async {
    server.perms = ['see_sizes', 'add_cloths'];
    await account.signIn('ada@example.test', 'right-password');
    final me = account.me!;
    expect(me.can('add_cloths'), isTrue);
    expect(me.can('amounts'), isFalse);
    expect(me.can('receipts'), isFalse);
    expect(me.teams.single.pending, isFalse);
    server.perms = null;
    await account.refresh();
    expect(account.me!.can('amounts'), isTrue, reason: 'admin');
  });

  test(
    'when what you may see changes, the team\'s work is read again',
    () async {
      server.perms = ['see_sizes', 'amounts'];
      await account.signIn('ada@example.test', 'right-password');
      addCloth();
      ledger.markSent({for (final op in ledger.waiting()) op.opId: 1});
      expect(Store(ledger).pieces(), hasLength(1));
      server.perms = ['see_sizes'];
      await account.refresh();
      expect(Store(ledger).pieces(), isEmpty, reason: 'old copy thrown away');
      expect(ledger.cursor, 0);
    },
  );

  test('taken out of the team, its work leaves this phone', () async {
    server.perms = ['see_sizes'];
    await account.signIn('ada@example.test', 'right-password');
    final photo = addCloth();
    server.removed = true;
    await account.refresh();
    expect(account.me!.shopId, isNull);
    expect(Store(ledger).pieces(), isEmpty);
    expect(files.has(photo), isFalse);
    expect(session.runner.value, isNull);
  });
}
