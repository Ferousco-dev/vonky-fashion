import 'package:flutter/foundation.dart';

import 'api.dart';
import 'ledger.dart';
import 'ledger_reset.dart';
import 'photo_sync.dart';

enum SyncState { idle, working, offline, signedOut, problem }

/// Sends waiting changes, then reads what other devices added. Safe to run
/// at any time and to stop halfway: the next run carries on.
class Sync {
  Sync(this.ledger, this.api, {this.photos});

  final Ledger ledger;
  final SyncApi api;
  final PhotoSync? photos;
  Future<SyncState>? _running;

  /// How many changes the server has refused so far.
  final refused = ValueNotifier(0);

  /// Runs once. A second call while one is running joins it.
  Future<SyncState> run() => _running ??= _run().whenComplete(() {
    _running = null;
  });

  Future<SyncState> _run() async {
    try {
      // Photos go first, so a cloth never reaches another device before
      // its picture is there to fetch.
      await photos?.upload();
      for (;;) {
        final batch = ledger.waiting();
        if (batch.isEmpty) break;
        final sent = await api.push(ledger.deviceId, batch);
        if (batch.any((op) => !sent.containsKey(op.opId))) {
          throw const ApiProblem('server_error');
        }
        final refused = [
          for (final e in sent.entries)
            if (e.value < 0) e.key,
        ];
        ledger.markSent({
          for (final e in sent.entries)
            if (e.value >= 0) e.key: e.value,
        });
        if (refused.isNotEmpty) {
          // Not allowed in this team: undo them here and say so.
          ledger.resync(refused: refused);
          this.refused.value += refused.length;
        }
      }
      for (;;) {
        final before = ledger.restarts;
        final page = await api.pull(ledger.cursor);
        // The copy was thrown away while this was on its way (permissions
        // changed): the reply is from before, so ask again from the start.
        if (ledger.restarts != before) continue;
        ledger.receive(page.ops, page.next);
        if (!page.more) break;
      }
      await photos?.download();
      return SyncState.idle;
    } on ApiProblem catch (problem) {
      return switch (problem.code) {
        'offline' => SyncState.offline,
        'signed_out' => SyncState.signedOut,
        _ => SyncState.problem,
      };
    }
  }
}
