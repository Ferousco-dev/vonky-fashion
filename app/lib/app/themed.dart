import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/brand/colors.dart';
import '../data/prefs.dart';

/// Picks light or dark from the setting and the phone, tells the colours,
/// and draws every screen again when it changes.
class Themed extends StatefulWidget {
  const Themed({super.key, required this.prefs, required this.builder});

  final Prefs prefs;

  /// Builds the app for the brightness in use.
  final Widget Function(BuildContext context, Brightness brightness) builder;

  @override
  State<Themed> createState() => _ThemedState();
}

class _ThemedState extends State<Themed> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.prefs.changed.addListener(_check);
    VonkyColors.dark = _dark;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.prefs.changed.removeListener(_check);
    super.dispose();
  }

  bool get _dark => widget.prefs.darkWhen(
    phoneDark:
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark,
  );

  @override
  void didChangePlatformBrightness() => _check();

  void _check() {
    if (_dark == VonkyColors.dark) return;
    VonkyColors.dark = _dark;
    setState(() {});
    // Colours are read while drawing, so every screen is drawn again,
    // even those that have nothing else to rebuild for.
    void again(Element element) {
      element.markNeedsBuild();
      element.visitChildren(again);
    }

    context.visitChildElements(again);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = VonkyColors.dark ? Brightness.dark : Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: VonkyColors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: widget.builder(context, brightness),
    );
  }
}
