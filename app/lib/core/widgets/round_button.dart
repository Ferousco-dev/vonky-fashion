import 'package:flutter/widgets.dart';

import '../brand/colors.dart';

/// A round icon button drawn by the app itself. Used on things that slide
/// or grow, where Apple's glass button cannot keep up with the movement.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.filled = false,
    this.flat = false,
  });

  final IconData icon;

  /// Read aloud by screen readers.
  final String label;

  /// Null turns the button off.
  final VoidCallback? onPressed;

  /// Black with a white icon, for the main action.
  final bool filled;

  /// No shadow, for Android's plain look.
  final bool flat;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Opacity(
        opacity: onPressed == null ? 0.3 : 1,
        child: SizedBox.square(
          dimension: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled
                  ? VonkyColors.ink
                  : (flat ? VonkyColors.soft : VonkyColors.white),
              boxShadow: flat
                  ? null
                  : [BoxShadow(color: VonkyColors.line, blurRadius: 12)],
            ),
            child: Icon(
              icon,
              size: 20,
              color: filled ? VonkyColors.white : VonkyColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
