import 'package:flutter/widgets.dart';

import '../data/account.dart';
import '../data/drafts.dart';
import '../data/photo_files.dart';
import '../data/prefs.dart';
import '../data/store.dart';
import 'session.dart';
import 'sync_runner.dart';

/// Hands the store, the photos and the sync to every screen.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.store,
    required this.files,
    required this.drafts,
    required this.prefs,
    required this.sync,
    this.account,
    this.session,
    this.stamp = 0,
    required super.child,
  });

  final Store store;
  final PhotoFiles files;
  final Drafts drafts;
  final Prefs prefs;

  /// Null when the app runs with no server (local use only).
  final Account? account;
  final Session? session;

  /// Null until this device is signed in and in a shop.
  final SyncRunner? sync;

  /// Goes up when the account changes, so screens that ask [can] redraw.
  final int stamp;

  /// May the person do this in their team? True with no server.
  bool can(String perm) => account?.me?.can(perm) ?? true;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope old) =>
      store != old.store || sync != old.sync || stamp != old.stamp;
}

/// Rebuilds whenever anything is saved, on this device or from another.
class Live extends StatelessWidget {
  const Live({super.key, required this.builder});

  final Widget Function(BuildContext context, Store store) builder;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return ValueListenableBuilder(
      valueListenable: store.ledger.revision,
      builder: (context, _, _) => builder(context, store),
    );
  }
}
