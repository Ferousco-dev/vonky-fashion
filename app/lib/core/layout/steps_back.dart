import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import '../brand/radii.dart';
import 'sheet.dart';

/// Put around the page that sheets open over. It steps back, with round
/// corners, while a sheet is up.
class StepsBack extends StatelessWidget {
  const StepsBack({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: VonkyColors.backdrop,
    child: ValueListenableBuilder(
      valueListenable: behindSheet,
      builder: (context, back, page) => Transform.scale(
        scale: 1 - 0.07 * back,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.sheet * back),
          child: page,
        ),
      ),
      child: child,
    ),
  );
}
