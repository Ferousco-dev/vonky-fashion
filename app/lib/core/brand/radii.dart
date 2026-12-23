/// Corner sizes, in one place. Set to sit with iOS 26 and 27, where sheets,
/// cards and fields are rounder than before. Change them here only.
abstract final class Radii {
  /// The top corners of a sheet.
  static const double sheet = 38;

  /// White cards and grouped lists.
  static const double card = 26;

  /// Text boxes.
  static const double field = 18;

  /// Photos in the grid.
  static const double photo = 22;

  /// Small boxes inside a row.
  static const double small = 12;
}
