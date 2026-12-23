import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/mark.dart';
import 'face.dart';

/// The picture across the top of the You page, the same for everyone,
/// with the mark in the clear space between the clock and your photo.
/// The picture is dark, so the clock and battery over it are light in
/// both themes.
class Cover extends StatelessWidget {
  const Cover({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/cover/cover.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: VonkyColors.backdrop),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            bottom: Face.size / 2,
          ),
          child: const Center(
            child: VonkyMark(size: 54, color: VonkyColors.onPhoto),
          ),
        ),
      ],
    ),
  );
}
