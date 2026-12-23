import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/desk/cells.dart';
import 'package:vonky_measure/desk/sort.dart';

Piece cloth(String who, String kind, {int? amount, int at = 0}) => Piece(
  id: who,
  clientId: who,
  clientName: who,
  kind: kind,
  amount: amount,
  versions: 0,
  createdAt: at,
);

void main() {
  final rows = [
    cloth('bola', 'Gown', amount: 9000, at: 2),
    cloth('Ada', 'agbada', at: 3),
    cloth('Chidi', 'Cap', amount: 2500, at: 1),
  ];
  List<String> names(String by, {required bool up}) => [
    for (final p in sorted(rows, by, up: up)) p.clientName,
  ];

  test('the customers table sorts by the heading clicked', () {
    expect(names('customer', up: true), ['Ada', 'bola', 'Chidi']);
    expect(names('cloth', up: true), ['Ada', 'Chidi', 'bola']);
    expect(names('amount', up: false), ['bola', 'Chidi', 'Ada']);
    expect(names('added', up: false), ['Ada', 'bola', 'Chidi']);
    expect(rows.first.clientName, 'bola', reason: 'the list given is kept');
  });

  test('a face shows the first and last initials', () {
    expect(initialsOf('Feranmi Oresajo'), 'FO');
    expect(initialsOf('  ada  '), 'A');
    expect(initialsOf('Ada Bisi Obi'), 'AO');
    expect(initialsOf(''), '?');
  });
}
