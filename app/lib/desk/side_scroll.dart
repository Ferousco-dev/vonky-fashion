import 'package:flutter/material.dart';

/// Gives [child] at least [width]. In a narrower window it scrolls sideways,
/// with a bar to drag, instead of squeezing the text.
class SideScroll extends StatefulWidget {
  const SideScroll({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  State<SideScroll> createState() => _SideScrollState();
}

class _SideScrollState extends State<SideScroll> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth >= widget.width) return widget.child;
      return Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: widget.width,
            height: box.maxHeight,
            child: widget.child,
          ),
        ),
      );
    },
  );
}
