import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import '../motion/springs.dart';

/// Pick one of a few choices. A pill-shaped track with a white pill that
/// slides to the choice, the shape these controls have on iOS 26 and 27.
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.choices,
    required this.picked,
    required this.onPicked,
  });

  /// Each value and the word shown for it, in order.
  final Map<T, String> choices;
  final T picked;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) {
    final values = choices.keys.toList();
    final at = values.indexOf(picked).clamp(0, values.length - 1);
    final calm = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 40,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: VonkyColors.skeleton,
          shape: StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: Duration(milliseconds: calm ? 0 : 240),
                curve: Springs.ease,
                // -1 is the first choice, 1 the last.
                alignment: Alignment(
                  values.length < 2 ? 0 : -1 + 2 * at / (values.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / values.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: VonkyColors.white,
                      shape: StadiumBorder(),
                      shadows: [
                        BoxShadow(color: VonkyColors.line, blurRadius: 6),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final value in values)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: value == picked,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPicked(value),
                          child: Center(
                            child: Text(
                              choices[value]!,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: value == picked
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: VonkyColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
