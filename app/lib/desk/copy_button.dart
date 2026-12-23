import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../core/brand/colors.dart';
import 'hover.dart';

/// A small button that copies [text]. When clicked it turns into a tick
/// and "Copied" for a moment, so no separate note is needed.
class CopyButton extends StatefulWidget {
  const CopyButton({
    super.key,
    required this.text,
    required this.label,
    this.dark = false,
  });

  final String text;
  final String label;

  /// Black with white words, for the main action on a panel.
  final bool dark;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  bool _copied = false;
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.text));
    setState(() => _copied = true);
    _back?.cancel();
    _back = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ink = widget.dark ? VonkyColors.white : VonkyColors.ink;
    final still = MediaQuery.disableAnimationsOf(context);
    final face = Row(
      key: ValueKey(_copied),
      mainAxisSize: MainAxisSize.min,
      children: [
        HugeIcon(
          icon: _copied
              ? HugeIcons.strokeRoundedTick02
              : HugeIcons.strokeRoundedCopy01,
          size: 16,
          color: ink,
        ),
        const SizedBox(width: 7),
        Text(
          _copied ? 'Copied' : widget.label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
        ),
      ],
    );
    final inside = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: AnimatedSize(
        duration: Duration(milliseconds: still ? 0 : 160),
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : 160),
          transitionBuilder: (child, fade) => FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.0).animate(fade),
              child: child,
            ),
          ),
          child: face,
        ),
      ),
    );
    return Semantics(
      button: true,
      liveRegion: true,
      child: widget.dark
          ? MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _copy,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: VonkyColors.ink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: inside,
                ),
              ),
            )
          : Hover(onTap: _copy, chosen: true, child: inside),
    );
  }
}
