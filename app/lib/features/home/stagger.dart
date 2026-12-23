import 'dart:ui';

/// Room under each photo for the name and the kind of cloth.
const _text = 50.0;
const _gap = 12.0;
const _rowGap = 18.0;

/// How tall a photo is for its width. A cloth keeps its shape by its id.
const _shapes = [1.5, 1.05, 1.3, 1.15, 1.42];

/// Where each tile sits: each goes under the shortest column so far, and
/// no tile has the same shape as the one before it.
List<Rect> staggered({
  required int count,
  required int columns,
  required double width,
  required String Function(int index) idOf,
}) {
  final tileWidth = (width - _gap * (columns - 1)) / columns;
  final bottoms = List.filled(columns, 0.0);
  final spots = <Rect>[];
  int? before;
  for (var i = 0; i < count; i++) {
    var shape = idOf(i).codeUnits.fold(0, (a, b) => a + b) % _shapes.length;
    if (shape == before) shape = (shape + 1) % _shapes.length;
    before = shape;
    var column = 0;
    for (var c = 1; c < columns; c++) {
      if (bottoms[c] < bottoms[column]) column = c;
    }
    final height = tileWidth * _shapes[shape] + _text;
    spots.add(
      Rect.fromLTWH(
        column * (tileWidth + _gap),
        bottoms[column],
        tileWidth,
        height,
      ),
    );
    bottoms[column] += height + _rowGap;
  }
  return spots;
}
