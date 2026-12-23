import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/sync.dart';

/// Keeps the device in step with the server with no button to press: when
/// the app opens or comes back to the front, a moment after every change,
/// and every so often. A failed run is tried again, waiting longer each time.
class SyncRunner with WidgetsBindingObserver {
  SyncRunner(this._sync) {
    _sync.ledger.revision.addListener(_soon);
    WidgetsBinding.instance.addObserver(this);
    _every = Timer.periodic(const Duration(minutes: 2), (_) => _go());
    _go();
  }

  /// Seconds to wait before each retry.
  static const _waits = [5, 15, 45, 120];

  final Sync _sync;
  final state = ValueNotifier(SyncState.idle);

  /// True until the first run after opening the app has finished.
  final starting = ValueNotifier(true);
  Timer? _wait;
  Timer? _every;
  int _failed = 0;

  /// Syncs now, without waiting for the next turn.
  Future<void> now() => _go();

  Future<void> _go() async {
    _wait?.cancel();
    state.value = SyncState.working;
    final result = await _sync.run();
    state.value = result;
    starting.value = false;
    if (result == SyncState.idle) {
      _failed = 0;
    } else if (result != SyncState.signedOut) {
      final seconds = _waits[min(_failed++, _waits.length - 1)];
      _wait = Timer(Duration(seconds: seconds), _go);
    }
  }

  void _soon() {
    if (_sync.ledger.waitingCount == 0) return;
    _wait?.cancel();
    _wait = Timer(const Duration(seconds: 2), _go);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _go();
  }

  void dispose() {
    _sync.ledger.revision.removeListener(_soon);
    WidgetsBinding.instance.removeObserver(this);
    _wait?.cancel();
    _every?.cancel();
  }
}
