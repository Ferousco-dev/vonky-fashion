import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../brand/colors.dart';

/// On a wide window a sheet is a box in the middle instead of sliding up
/// from the bottom. Esc or a click outside closes it.
Future<T?> showBox<T>(BuildContext context, Widget child, {bool snug = false}) {
  final calm = MediaQuery.disableAnimationsOf(context);
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: VonkyColors.scrim,
      transitionDuration: Duration(milliseconds: calm ? 0 : 160),
      reverseTransitionDuration: Duration(milliseconds: calm ? 0 : 120),
      pageBuilder: (context, _, _) {
        final room = MediaQuery.sizeOf(context).height - 80;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 520, maxHeight: room),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Material(
                color: VonkyColors.group,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: snug
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: child,
                        )
                      : SizedBox(height: math.min(room, 760), child: child),
                ),
              ),
            ),
          ),
        );
      },
      transitionsBuilder: (_, arriving, _, box) =>
          FadeTransition(opacity: arriving, child: box),
    ),
  );
}
