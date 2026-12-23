import 'dart:convert';

/// The kinds of change the app can make. The server accepts only these.
abstract final class Kinds {
  static const clientAdd = 'client.add';
  static const clientEdit = 'client.edit';
  static const garmentAdd = 'garment.add';
  static const garmentEdit = 'garment.edit';
  static const receiptAdd = 'receipt.add';
  static const measurementAdd = 'measurement.add';
  static const photoAdd = 'photo.add';
}

/// One change, made once on one device. It is never edited afterwards.
/// [opId] is its key: sending it twice stores it once.
class Op {
  const Op({
    required this.opId,
    required this.deviceId,
    required this.kind,
    required this.entityId,
    required this.payload,
    required this.createdAt,
    this.seq,
  });

  final String opId;
  final String deviceId;
  final String kind;
  final String entityId;
  final Map<String, Object?> payload;
  final int createdAt;

  /// Its place in the server ledger. Null until the server has it.
  final int? seq;

  Map<String, Object?> toPush() => {
    'op_id': opId,
    'kind': kind,
    'entity_id': entityId,
    'payload': payload,
    'created_at': createdAt,
  };

  factory Op.fromPull(Map<String, Object?> json) => Op(
    opId: json['op_id']! as String,
    deviceId: json['device_id']! as String,
    kind: json['kind']! as String,
    entityId: json['entity_id']! as String,
    payload: (json['payload']! as Map).cast<String, Object?>(),
    createdAt: json['created_at']! as int,
    seq: json['seq']! as int,
  );

  factory Op.fromRow(Map<String, Object?> row) => Op(
    opId: row['op_id']! as String,
    deviceId: row['device_id']! as String,
    kind: row['kind']! as String,
    entityId: row['entity_id']! as String,
    payload: (jsonDecode(row['payload']! as String) as Map)
        .cast<String, Object?>(),
    createdAt: row['created_at']! as int,
    seq: row['seq'] as int?,
  );
}
