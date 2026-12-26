import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import 'hover.dart';

/// One column of a table row: [width] wide, or a share of what is left.
Widget tableCell(Widget child, {double? width, bool right = false}) {
  final cell = Align(
    alignment: right ? Alignment.centerRight : Alignment.centerLeft,
    child: child,
  );
  return width == null
      ? Expanded(child: cell)
      : SizedBox(width: width, child: cell);
}

/// Wide enough for "Yesterday 09:30", the longest date a table shows.
const dateWidth = 116.0;

/// Wide enough for a price in the millions, and its heading.
const moneyWidth = 100.0;

/// The least a name needs before other columns make room for it.
const nameWidth = 110.0;

/// A line of text in a table, cut short if it does not fit.
Widget tableText(String text, {bool strong = false, bool quiet = false}) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          color: quiet ? VonkyColors.muted : VonkyColors.ink,
        ),
      ),
    );

/// A heading you click to sort by. The one in use is dark, with an arrow.
Widget sortHead(
  String id,
  String label, {
  double? width,
  required String by,
  required bool up,
  required ValueChanged<String> onSort,
  bool right = false,
}) => tableCell(
  Hover(
    onTap: () => onSort(id),
    radius: 10,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Text(
        by == id ? '$label ${up ? '\u2191' : '\u2193'}' : label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: by == id ? VonkyColors.ink : VonkyColors.muted,
        ),
      ),
    ),
  ),
  width: width,
  right: right,
);

/// The first letters of the first and last name: "Feranmi Oresajo" is FO.
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  final first = words.first.characters.first;
  final last = words.length > 1 ? words.last.characters.first : '';
  return '$first$last'.toUpperCase();
}

/// A round grey face with a person's initials, the way Apple draws one.
Widget initial(String name, {double size = 30}) => Container(
  width: size,
  height: size,
  alignment: Alignment.center,
  decoration: const BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [VonkyColors.faceTop, VonkyColors.faceBottom],
    ),
  ),
  child: Text(
    initialsOf(name),
    style: TextStyle(
      fontSize: size * 0.4,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w500,
      color: VonkyColors.faceInk,
    ),
  ),
);
