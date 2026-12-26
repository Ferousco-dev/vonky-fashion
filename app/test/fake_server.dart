import 'dart:typed_data';

import 'package:vonky_measure/data/api.dart';
import 'package:vonky_measure/data/op.dart';

/// Keeps the same promises as the real server: a change is stored once per
/// key and handed back in order. Can be told to fail, to act like bad signal.
class FakeServer implements SyncApi {
  final ledger = <Op>[];
  final _seqs = <String, int>{};

  /// Fails the next push before anything is stored.
  bool dropNextPush = false;

  /// Kinds of change this person is not allowed to make.
  final refuse = <String>{};

  /// Stores the next push, then fails, as if the reply got lost.
  bool loseNextReply = false;
  bool offline = false;
  int pageSize = 500;
  int pushes = 0;
  final photos = <String, Uint8List>{};
  int photoPuts = 0;

  /// Runs once while a read is on its way back, as the network would allow.
  void Function()? duringPull;

  @override
  Future<void> putPhoto(String id, Uint8List bytes) async {
    if (offline) throw const ApiProblem('offline');
    if (bytes.length > 100) throw const ApiProblem('too_large');
    photoPuts++;
    photos.putIfAbsent(id, () => bytes);
  }

  @override
  Future<Uint8List?> getPhoto(String id) async {
    if (offline) throw const ApiProblem('offline');
    return photos[id];
  }

  @override
  Future<Map<String, int>> push(String deviceId, List<Op> ops) async {
    pushes++;
    if (offline) throw const ApiProblem('offline');
    if (dropNextPush) {
      dropNextPush = false;
      throw const ApiProblem('offline');
    }
    for (final op in ops) {
      if (refuse.contains(op.kind)) continue;
      if (_seqs.containsKey(op.opId)) continue;
      final seq = ledger.length + 1;
      _seqs[op.opId] = seq;
      ledger.add(
        Op(
          opId: op.opId,
          deviceId: deviceId,
          kind: op.kind,
          entityId: op.entityId,
          payload: op.payload,
          createdAt: op.createdAt,
          seq: seq,
        ),
      );
    }
    if (loseNextReply) {
      loseNextReply = false;
      throw const ApiProblem('offline');
    }
    return {for (final op in ops) op.opId: _seqs[op.opId] ?? -1};
  }

  @override
  Future<PullPage> pull(int after) async {
    if (offline) throw const ApiProblem('offline');
    final rest = ledger.where((op) => op.seq! > after).toList();
    final page = rest.take(pageSize).toList();
    final meanwhile = duringPull;
    duringPull = null;
    meanwhile?.call();
    return PullPage(
      page,
      page.isEmpty ? after : page.last.seq!,
      rest.length > page.length,
    );
  }
}
