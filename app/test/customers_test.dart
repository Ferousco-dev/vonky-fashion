import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/customers.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/store.dart';

Store newStore() => Store(Ledger(LocalDb.inMemory()));

String add(Store store, String who, {String kind = 'Cap', int? amount}) =>
    store.addPiece(
      clientName: who,
      ageGroup: 'adult',
      kind: kind,
      photoId: Ledger.newId(),
      amount: amount,
    );

void main() {
  test('typing a name suggests the customers that start with it', () {
    final store = newStore();
    for (final who in ['Ade Bello', 'Adeola Obi', 'Bisi Ade', 'Chidi']) {
      add(store, who);
    }
    List<String> names(String typed) => [
      for (final c in store.named(typed)) c.name,
    ];
    expect(names(''), isEmpty);
    expect(names('a'), containsAll(['Ade Bello', 'Adeola Obi', 'Bisi Ade']));
    expect(names('a'), isNot(contains('Chidi')));
    expect(names('ADE').take(2), unorderedEquals(['Ade Bello', 'Adeola Obi']));
    expect(names('adeo'), ['Adeola Obi']);
    expect(names('zed'), isEmpty, reason: 'no match, no suggestion');
    expect(names('%'), isEmpty, reason: 'a percent sign is not a wildcard');
  });

  test('a picked customer gets the cloth, and the list counts it', () {
    final store = newStore();
    add(store, 'Ada Obi', amount: 5000);
    final ada = store.named('ada').single;
    store.addPiece(
      clientName: 'Ada Obi',
      knownId: ada.id,
      ageGroup: 'adult',
      kind: 'Gown',
      photoId: Ledger.newId(),
      amount: 2000,
    );
    add(store, 'Bola');
    final all = store.customers();
    expect([for (final c in all) c.name], ['Ada Obi', 'Bola']);
    expect(all.first.cloths, 2);
    expect(all.first.total, 7000);
    expect(all.last.total, isNull);
    // Both were added in the same instant, so their order is not fixed.
    expect(
      store.piecesOf(ada.id).map((p) => p.kind),
      unorderedEquals(['Gown', 'Cap']),
    );
    expect(store.customers(search: 'bol').single.name, 'Bola');
  });
}
