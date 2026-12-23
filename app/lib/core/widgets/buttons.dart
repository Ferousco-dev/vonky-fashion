import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';

import '../brand/colors.dart';
import '../platform/plain.dart';
import 'round_button.dart';

/// Buttons in Vonky colours: Apple's own (Liquid Glass) on iPhone, plain
/// flat ones on Android.

/// The one main action on a screen: full width, in the ink colour.
/// Drawn by the app, not by Apple: a native button is drawn above every
/// sheet, so it showed through as thin lines.
class MainButton extends StatelessWidget {
  const MainButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: Container(
          width: double.infinity,
          height: 54,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: VonkyColors.ink,
            shape: const StadiumBorder(),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VonkyColors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Round glass icon button, e.g. back or add.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.symbol,
    required this.label,
    this.onPressed,
    this.prominent = false,
  });

  /// Filled black, for the main action such as Add.
  final bool prominent;
  final String symbol;

  /// Read aloud by screen readers.
  final String label;
  final VoidCallback? onPressed;

  /// The same pictures in Google's icon set, for Android.
  static const _plain = {'chevron.left': Icons.arrow_back, 'plus': Icons.add};

  @override
  Widget build(BuildContext context) {
    if (plainLook) {
      return RoundButton(
        icon: _plain[symbol] ?? Icons.circle_outlined,
        label: label,
        onPressed: onPressed,
        filled: prominent,
        flat: true,
      );
    }
    return CNButton.icon(
      icon: CNSymbol(
        symbol,
        size: prominent ? 17 : 15,
        color: prominent ? VonkyColors.white : null,
      ),
      onPressed: onPressed,
      tint: VonkyColors.ink,
      config: CNButtonConfig(
        style: prominent ? CNButtonStyle.prominentGlass : CNButtonStyle.glass,
      ),
      semanticLabel: label,
    );
  }
}
