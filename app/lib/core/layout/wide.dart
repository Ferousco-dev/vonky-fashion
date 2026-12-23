import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// True on a window wide enough for a desktop layout: a sidebar, dialogs in
/// the middle and a cloth opening at the side.
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 700;

/// True on a Mac, Windows or Linux computer.
bool get desktop => !{
  TargetPlatform.iOS,
  TargetPlatform.android,
}.contains(defaultTargetPlatform);

/// Keeps a page readable on a wide window: no wider than [width], in the
/// middle. On a phone it changes nothing.
class Narrow extends StatelessWidget {
  const Narrow({super.key, this.width = 680, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
