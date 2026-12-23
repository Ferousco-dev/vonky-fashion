import 'package:flutter/material.dart';

import '../brand/colors.dart';
import '../brand/radii.dart';
import '../motion/springs.dart';
import 'dialog_box.dart';
import 'wide.dart';

/// How far the page under the first sheet has stepped back: 0 flat, 1 back.
final behindSheet = ValueNotifier(0.0);

/// How many sheets are open, one over another.
int _open = 0;

/// Opens [child] as a sheet from the bottom with the round top corners of
/// iOS 26 and 27. Sheets stack: the page steps back under the first sheet,
/// and a sheet steps back when another opens over it. [snug] makes the
/// sheet only as tall as what is in it.
/// Close it with its buttons, a tap outside, or a pull down on its top.
Future<T?> showSheet<T>(
  BuildContext context,
  Widget child, {
  bool snug = false,
}) {
  if (isWide(context)) return showBox<T>(context, child, snug: snug);
  final calm = MediaQuery.disableAnimationsOf(context);
  final depth = _open++;
  final route = PageRouteBuilder<T>(
    opaque: false,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: VonkyColors.scrim,
    transitionDuration: Duration(milliseconds: calm ? 0 : 380),
    reverseTransitionDuration: Duration(milliseconds: calm ? 0 : 280),
    pageBuilder: (_, _, _) => _Sheet(depth: depth, snug: snug, child: child),
    transitionsBuilder: (_, arriving, covered, page) => SlideTransition(
      position: arriving.drive(
        Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Springs.ease)),
      ),
      // Steps back when another sheet opens over this one.
      child: AnimatedBuilder(
        animation: covered,
        builder: (_, page) {
          final back = Springs.ease.transform(covered.value);
          return Transform.translate(
            offset: Offset(0, -10 * back),
            child: Transform.scale(
              scale: 1 - 0.06 * back,
              alignment: Alignment.topCenter,
              child: page,
            ),
          );
        },
        child: page,
      ),
    ),
  );
  final closed = Navigator.of(context, rootNavigator: true).push(route);
  if (depth == 0) {
    final arriving = route.animation!;
    arriving.addListener(
      () => behindSheet.value = Springs.ease.transform(arriving.value),
    );
  }
  return closed.whenComplete(() => _open--);
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.depth, required this.snug, required this.child});

  final int depth;
  final bool snug;
  final Widget child;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  /// How far the sheet has been pulled down, in points.
  double _pulled = 0;

  void _release(DragEndDetails drag) {
    if (_pulled > 120 || (drag.primaryVelocity ?? 0) > 700) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _pulled = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    // Each sheet sits a little lower than the one under it.
    final top = pad.top + 10 + 14.0 * widget.depth;
    final sheet = Transform.translate(
      offset: Offset(0, _pulled),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
        child: Material(
          color: VonkyColors.group,
          child: Stack(
            children: [
              // Ends above the keyboard, so the box being typed in is
              // always in view.
              Padding(
                padding: EdgeInsets.only(
                  bottom:
                      MediaQuery.viewInsetsOf(context).bottom +
                      (widget.snug ? pad.bottom + 12 : 0),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: widget.child,
                ),
              ),
              // The strip you pull. It sits between the two buttons.
              Positioned(
                top: 0,
                left: 72,
                right: 72,
                height: 64,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onVerticalDragUpdate: (drag) => setState(
                    () => _pulled = (_pulled + drag.delta.dy).clamp(0, 900),
                  ),
                  onVerticalDragEnd: _release,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: widget.snug
          ? Align(alignment: Alignment.bottomCenter, child: sheet)
          : sheet,
    );
  }
}
