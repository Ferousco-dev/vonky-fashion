import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/features/home/stagger.dart';

void main() {
  List<Rect> lay(int count, {String Function(int)? idOf}) => staggered(
    count: count,
    columns: 2,
    width: 360,
    idOf: idOf ?? (i) => 'cloth-$i',
  );

  test('tiles next to each other are never the same height', () {
    final spots = lay(40);
    for (var i = 1; i < spots.length; i++) {
      expect(spots[i].height, isNot(spots[i - 1].height));
    }
    // Even when every cloth would pick the same shape.
    final same = lay(6, idOf: (_) => 'x');
    expect(same[0].height, isNot(same[1].height));
  });

  test('tiles fill the shortest column and never overlap', () {
    final spots = lay(40);
    for (var i = 0; i < spots.length; i++) {
      for (var j = 0; j < i; j++) {
        expect(spots[i].overlaps(spots[j]), isFalse);
      }
    }
    final left = spots.where((r) => r.left == 0).length;
    expect(left, inInclusiveRange(15, 25), reason: 'both columns are used');
    expect(spots.every((r) => r.right <= 360), isTrue);
  });
}
