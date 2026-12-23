import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import '../platform/plain.dart';
import 'plain_toast.dart';

/// Small note that goes away by itself ("Saved"): from the top on iPhone,
/// a bar at the bottom on Android.
abstract final class Toast {
  static void done(BuildContext context, String message) =>
      _show(context, message, 'checkmark.circle.fill', VonkyColors.success);

  static void problem(BuildContext context, String message) => _show(
    context,
    message,
    'exclamationmark.circle.fill',
    VonkyColors.danger,
  );

  static void _show(
    BuildContext context,
    String message,
    String symbol,
    Color color,
  ) {
    if (plainLook) return showPlainToast(context, message);
    CNToast.show(
      context: context,
      message: message,
      icon: CNIcon(symbol: CNSymbol(symbol, size: 22, color: color)),
      position: CNToastPosition.top,
      duration: CNToastDuration.short,
    );
  }
}
