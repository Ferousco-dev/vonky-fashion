import 'package:flutter/widgets.dart';

import '../brand/colors.dart';

/// A grey block with a slow sheen, shown where something is still loading.
/// It stands still when the phone asks for less motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.radius = 0});

  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _sweep.stop() : _sweep.repeat();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _sweep,
    builder: (context, _) {
      // The sheen starts off the left edge and leaves off the right.
      final x = -2 + 4 * _sweep.value;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(x - 1, 0),
            end: Alignment(x + 1, 0),
            colors: [
              VonkyColors.skeleton,
              VonkyColors.sheen,
              VonkyColors.skeleton,
            ],
          ),
        ),
        child: const SizedBox.expand(),
      );
    },
  );
}
