import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../core/brand/mark.dart';
import '../core/widgets/buttons.dart';
import '../core/widgets/field.dart';

/// Signing in on a desktop, after Lumo: a plain page with the name in the
/// corner and one narrow column in the middle. It has its own sizes and
/// does not borrow the phone's.
class DeskAuth extends StatelessWidget {
  const DeskAuth({
    super.key,
    required this.title,
    required this.line,
    required this.children,
    required this.action,
    required this.onAction,
    this.problem,
    this.below = const [],
  });

  final String title;
  final String line;
  final List<Widget> children;
  final String action;
  final VoidCallback? onAction;
  final String? problem;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: VonkyColors.white,
    child: Stack(
      children: [
        // Under the close, minimise and zoom buttons.
        Positioned(
          left: 28,
          top: 44,
          child: Text(
            'Vonky',
            style: TextStyle(
              fontSize: 24,
              letterSpacing: -0.8,
              fontWeight: FontWeight.w900,
              color: VonkyColors.ink,
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            // A little above the true middle, as the eye expects.
            padding: const EdgeInsets.fromLTRB(16, 90, 16, 120),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: LabelInside(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: VonkyMark(size: 52)),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        height: 1.2,
                        letterSpacing: -0.8,
                        fontWeight: FontWeight.w700,
                        color: VonkyColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      line,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: VonkyColors.muted,
                      ),
                    ),
                    const SizedBox(height: 30),
                    ...children,
                    if (problem != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            problem!,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: VonkyColors.danger,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    MainButton(label: action, onPressed: onAction),
                    const SizedBox(height: 14),
                    ...below,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
