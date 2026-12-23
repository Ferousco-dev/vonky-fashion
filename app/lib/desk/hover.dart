import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';

/// Something you can click on a desktop. Under the pointer it gets a faint
/// tint and a hand. The chosen one keeps a soft tint. Nothing is raised.
class Hover extends StatefulWidget {
  const Hover({
    super.key,
    required this.onTap,
    required this.child,
    this.chosen = false,
    this.radius = 12,
  });

  final VoidCallback? onTap;
  final Widget child;
  final bool chosen;
  final double radius;

  @override
  State<Hover> createState() => _HoverState();
}

class _HoverState extends State<Hover> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final lit = _over && widget.onTap != null && !widget.chosen;
    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            // Flat: the chosen one is a soft tint, a touch darker than hover.
            color: widget.chosen
                ? VonkyColors.chosen
                : (lit ? VonkyColors.hover : null),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
