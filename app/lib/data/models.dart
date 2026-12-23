import 'dart:convert';

/// A cloth on the home grid: its photo, who it is for and what it is.
class Piece {
  const Piece({
    required this.id,
    required this.clientId,
    required this.clientName,
    this.ageGroup,
    this.phone,
    required this.kind,
    this.photoId,
    this.amount,
    required this.versions,
    this.createdAt,
  });

  final String id;
  final String clientId;
  final String clientName;

  /// 'child', 'teen' or 'adult'.
  final String? ageGroup;
  final String? phone;

  /// What is being sewn, e.g. "Cap".
  final String kind;
  final String? photoId;

  /// The amount agreed, in whole naira. Null when none was set.
  final int? amount;
  final int versions;

  /// When the cloth was added, in milliseconds. Null in a hand-made one.
  final int? createdAt;

  factory Piece.fromRow(Map<String, Object?> r) => Piece(
    id: r['id']! as String,
    clientId: r['client_id']! as String,
    clientName: r['client_name'] as String? ?? 'Client',
    ageGroup: r['age_group'] as String?,
    phone: r['phone'] as String?,
    kind: r['kind'] as String? ?? r['name']! as String,
    photoId: r['photo_id'] as String?,
    amount: r['amount'] as int?,
    versions: r['versions']! as int,
    createdAt: r['created_at'] as int?,
  );
}

/// The values on a form: a unit and a size for each part.
class Sizes {
  const Sizes(this.unit, this.values);

  final String unit;
  final Map<String, double> values;

  static Map<String, double> read(String json) => (jsonDecode(json) as Map).map(
    (k, v) => MapEntry(k as String, (v as num).toDouble()),
  );

  bool same(Sizes other) =>
      unit == other.unit &&
      values.length == other.values.length &&
      values.entries.every((e) => other.values[e.key] == e.value);
}

/// One saved set of measurements. Saving again makes a new one.
class Version {
  const Version({
    required this.id,
    required this.garmentId,
    this.parentId,
    required this.unit,
    required this.values,
    this.note,
    required this.deviceId,
    required this.createdAt,
  });

  final String id;
  final String garmentId;

  /// The version this one was started from, if any.
  final String? parentId;
  final String unit;
  final Map<String, double> values;
  final String? note;
  final String deviceId;
  final DateTime createdAt;

  Sizes get sizes => Sizes(unit, values);

  factory Version.fromRow(Map<String, Object?> r) => Version(
    id: r['id']! as String,
    garmentId: r['garment_id']! as String,
    parentId: r['parent_id'] as String?,
    unit: r['unit']! as String,
    values: Sizes.read(r['vals']! as String),
    note: r['note'] as String?,
    deviceId: r['device_id']! as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at']! as int),
  );
}
