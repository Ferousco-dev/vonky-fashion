import '../layout/wide.dart';
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import '../brand/radii.dart';

OverlayEntry? _showing;
Timer? _leaving;

/// Google's kind of note: a dark bar near the bottom that leaves by itself.
/// A new note replaces the one that is showing.
void showPlainToast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _leaving?.cancel();
  _showing?.remove();
  final entry = OverlayEntry(
    builder: (context) {
      // On a wide window it is a small pill in the middle, as wide as its
      // words. On a phone it is a bar above the tabs.
      final wide = isWide(context) && desktop;
      final note = DecoratedBox(
        decoration: BoxDecoration(
          color: VonkyColors.ink,
          borderRadius: BorderRadius.circular(wide ? 999 : Radii.small),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 18 : 16,
            vertical: wide ? 10 : 14,
          ),
          child: Text(
            message,
            style: TextStyle(
              fontFamily: 'Satoshi',
              fontSize: wide ? 14 : 15,
              fontWeight: FontWeight.w500,
              color: VonkyColors.white,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      );
      return Positioned(
        left: 16,
        right: 16,
        bottom: wide ? 28 : MediaQuery.paddingOf(context).bottom + 88,
        child: IgnorePointer(
          child: Semantics(
            liveRegion: true,
            child: wide ? Center(child: note) : note,
          ),
        ),
      );
    },
  );
  _showing = entry;
  overlay.insert(entry);
  _leaving = Timer(const Duration(milliseconds: 2600), () {
    entry.remove();
    if (_showing == entry) _showing = null;
  });
}
