import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/drafts.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/op.dart';
import 'package:vonky_measure/data/store.dart';

Store newStore() => Store(Ledger(LocalDb.inMemory()));

String cloth(Store store, {String who = 'Ada Obi', String kind = 'Agbada'}) =>
    store.addPiece(
      clientName: who,
      ageGroup: 'adult',
      kind: kind,
      photoId: Ledger.newId(),
    );

Sizes inches(Map<String, double> values) => Sizes('in', values);

Op remote(Op op, int seq, {Map<String, Object?>? payload, String? opId}) => Op(
  opId: opId ?? op.opId,
  deviceId: op.deviceId,
  kind: op.kind,
  entityId: op.entityId,
  payload: payload ?? op.payload,
  createdAt: op.createdAt,
  seq: seq,
);

void main() {
  test('works with no connection: saved and shown straight away', () {
    final store = newStore();
    final id = cloth(store, who: ' Ada Obi ');
    store.addMeasurement(garmentId: id, sizes: inches({'chest': 40}));

    final piece = store.pieces().single;
    expect(
      (piece.clientName, piece.kind, piece.ageGroup, piece.versions),
      ('Ada Obi', 'Agbada', 'adult', 1),
    );
    expect(piece.photoId, isNotNull);
    expect(store.versions(id).single.values, {'chest': 40.0});
    expect(store.ledger.waitingCount, 3);
  });

  test('a second cloth for the same person does not add them twice', () {
    final store = newStore();
    cloth(store);
    store.addPiece(
      clientName: 'ada obi',
      phone: ' 0801 234 5678 ',
      ageGroup: 'adult',
      kind: 'Cap',
      photoId: Ledger.newId(),
    );
    final people = store.ledger.db.select('SELECT count(*) AS n FROM clients');
    expect(people.single['n'], 1);
    expect(store.pieces().map((p) => p.phone).toSet(), {'0801 234 5678'});
    expect(store.pieces(), hasLength(2));
    expect(store.kinds(), unorderedEquals(['Cap', 'Agbada']));
  });

  test('saving again adds a version and keeps the old one', () {
    final store = newStore();
    final id = cloth(store);
    final first = store.addMeasurement(
      garmentId: id,
      sizes: inches({'chest': 40, 'waist': 34}),
    );
    store.addMeasurement(
      garmentId: id,
      parentId: first,
      sizes: inches({'chest': 41, 'waist': 34}),
    );
    final versions = store.versions(id);
    expect(versions.map((v) => v.values['chest']).toSet(), {40.0, 41.0});
    expect(versions.firstWhere((v) => v.id == first).values['chest'], 40.0);
  });

  test('the same change arriving twice is kept once', () {
    final store = newStore();
    cloth(store);
    final op = store.ledger.waiting().last;
    store.ledger.receive([remote(op, 7), remote(op, 7)], 7);
    expect(store.pieces(), hasLength(1));
    expect(store.ledger.waitingCount, 1);
    expect(store.ledger.cursor, 7);
  });

  test('a measurement can never be replaced by another change', () {
    final store = newStore();
    final ledger = store.ledger;
    final garment = Ledger.newId();
    final id = store.addMeasurement(
      garmentId: garment,
      sizes: inches({'chest': 40}),
    );
    final original = ledger.waiting().single;
    final changed = {
      ...original.payload,
      'values': {'chest': 99},
    };

    // Same key, different numbers.
    ledger.receive([remote(original, 1, payload: changed)], 1);
    // A new key that claims the same measurement.
    ledger.receive([
      remote(original, 2, payload: changed, opId: Ledger.newId()),
    ], 2);

    expect(store.versions(garment).single.id, id);
    expect(store.versions(garment).single.values, {'chest': 40.0});
  });

  test('an old change arriving again does not undo a newer one', () {
    final store = newStore();
    final ledger = store.ledger;
    cloth(store, who: 'Ada');
    final client = store.pieces().single.clientId;
    final rename = ledger.record(Kinds.clientEdit, client, {'name': 'Ada Obi'});
    ledger.record(Kinds.clientEdit, client, {'name': 'Ada Obi-James'});

    ledger.receive([remote(rename, 2)], 2);

    expect(store.pieces().single.clientName, 'Ada Obi-James');
  });

  test('search looks at the person and the kind; % and _ are plain text', () {
    final store = newStore();
    cloth(store, who: 'Ada Obi', kind: 'Cap');
    cloth(store, who: '100% Cotton Ltd', kind: 'Gown');
    expect(store.pieces(search: 'ada').single.kind, 'Cap');
    expect(store.pieces(search: 'gow').single.clientName, '100% Cotton Ltd');
    expect(store.pieces(search: '%').single.kind, 'Gown');
    expect(store.pieces(search: '_'), isEmpty);
  });

  test('typing saves by itself and one visit becomes one new version', () {
    final store = newStore();
    final drafts = Drafts(store);
    final id = cloth(store);
    final base = store.addMeasurement(
      garmentId: id,
      sizes: inches({'chest': 40}),
    );

    drafts.save(id, base, inches({'chest': 4}));
    drafts.save(id, base, inches({'chest': 41}));
    drafts.save(id, base, inches({'chest': 41, 'waist': 34}));
    expect(store.versions(id), hasLength(1), reason: 'not a version yet');
    expect(drafts.commit(id), isTrue);
    expect(drafts.commit(id), isFalse, reason: 'a draft is used once');

    final versions = store.versions(id);
    expect(versions, hasLength(2));
    final added = versions.firstWhere((v) => v.id != base);
    expect(added.parentId, base);
    expect(added.values, {'chest': 41.0, 'waist': 34.0});
    expect(versions.firstWhere((v) => v.id == base).values, {'chest': 40.0});
  });

  test('a visit that changes nothing adds no version', () {
    final store = newStore();
    final drafts = Drafts(store);
    final id = cloth(store);
    final base = store.addMeasurement(
      garmentId: id,
      sizes: inches({'chest': 40}),
    );
    drafts.save(id, base, inches({'chest': 40}));
    expect(drafts.commit(id), isFalse);
    drafts.save(id, base, inches({}));
    expect(drafts.commit(id), isFalse);
    expect(store.versions(id), hasLength(1));
  });

  test('an edit cut short by closing the app is finished next time', () {
    final store = newStore();
    final id = cloth(store);
    Drafts(store).save(id, null, inches({'head': 22.5}));
    Drafts(store).commitAll();
    expect(store.versions(id).single.values, {'head': 22.5});
  });

  test('a new cap starts with the parts of the last cap', () {
    final store = newStore();
    final old = cloth(store, kind: 'Cap');
    store.addMeasurement(
      garmentId: old,
      sizes: inches({'head': 22, 'depth': 4}),
    );
    cloth(store, who: 'Bola', kind: ' cap ');
    expect(store.partsFor('CAP'), ['head', 'depth']);
    expect(store.partsFor('Gown'), isEmpty);
  });

  test('a photo taken here waits to be sent; one from elsewhere does not', () {
    final store = newStore();
    cloth(store);
    final mine = store.ledger.waiting().last;
    final theirs = Op(
      opId: Ledger.newId(),
      deviceId: 'another-device',
      kind: Kinds.garmentAdd,
      entityId: Ledger.newId(),
      payload: {...mine.payload, 'photo_id': Ledger.newId()},
      createdAt: 5,
      seq: 9,
    );
    store.ledger.receive([theirs], 9);
    final rows = store.ledger.db.select('SELECT id, uploaded FROM photos');
    expect(
      {for (final r in rows) r['id']: r['uploaded']},
      {mine.payload['photo_id']: 0, theirs.payload['photo_id']: 1},
    );
  });
}
