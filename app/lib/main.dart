import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/session.dart';
import 'data/account.dart';
import 'data/drafts.dart';
import 'data/ledger.dart';
import 'data/prefs.dart';
import 'data/storage_io.dart'
    if (dart.library.js_interop) 'data/storage_web.dart';
import 'data/store.dart';

/// Set when running against a server during development, e.g.
/// flutter run --dart-define=VONKY_API=http://127.0.0.1:8791
const _set = String.fromEnvironment('VONKY_API');

/// In a browser the server is the site the page came from.
final _api = _set.isEmpty && kIsWeb ? Uri.base.origin : _set;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (db, files) = await openStorage();
  final ledger = Ledger(db);
  final store = Store(ledger);
  // An edit the app was closed in the middle of becomes a version now.
  final drafts = Drafts(store)..commitAll();
  final prefs = Prefs(ledger.db);
  // With no server set, the app works on this device only.
  final session = _api.isEmpty
      ? null
      : Session(
          account: Account(prefs, base: Uri.parse(_api)),
          ledger: ledger,
          files: files,
        );
  session?.updates.start();
  runApp(
    VonkyApp(
      store: store,
      files: files,
      drafts: drafts,
      prefs: prefs,
      session: session,
    ),
  );
}
