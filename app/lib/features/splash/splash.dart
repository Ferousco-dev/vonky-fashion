import 'package:flutter/widgets.dart';

import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/brand/mark.dart';
import '../../core/motion/springs.dart';
import 'splash_page.dart';

/// The opening moment. The mark pops in, rests, then lifts away as the
/// shape of the home page rises under it, and the real page takes over.
/// A tap skips it. With reduced motion the mark just shows, then is gone.
class Splash extends StatefulWidget {
  const Splash({super.key, required this.child});

  /// The cover drawn over the app while the splash plays.
  static const cover = ValueKey('splash cover');

  final Widget child;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..addStatusListener(_ended);
  bool _started = false;
  bool _done = false;

  static Animation<double> _part(
    Animation<double> run,
    double from,
    double to,
    Curve curve,
  ) => CurvedAnimation(
    parent: run,
    curve: Interval(from, to, curve: curve),
  );

  @override
  void initState() {
    super.initState();
    // Apple's tab bar is drawn above the app, so it waits out the splash.
    coveringTabs.value++;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.duration = const Duration(milliseconds: 500);
    }
    _run.forward();
  }

  void _ended(AnimationStatus status) {
    if (status == AnimationStatus.completed) _finish();
  }

  void _finish() {
    if (_done) return;
    _run.stop();
    coveringTabs.value--;
    setState(() => _done = true);
  }

  @override
  void dispose() {
    if (!_done) coveringTabs.value--;
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    final calm = MediaQuery.disableAnimationsOf(context);
    final height = MediaQuery.sizeOf(context).height;
    final pop = _part(_run, 0, 0.2, Springs.soft);
    final lift = _part(_run, 0.5, 0.78, Curves.easeInCubic);
    final rise = _part(_run, 0.52, 0.84, Springs.ease);
    final leave = _part(_run, 0.86, 1, Curves.easeOut);
    return Stack(
      children: [
        widget.child,
        Semantics(
          key: Splash.cover,
          label: 'Vonky is opening',
          button: true,
          onTapHint: 'Skip',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _finish,
            child: AnimatedBuilder(
              animation: _run,
              builder: (context, _) => Opacity(
                opacity: calm ? 1 : 1 - leave.value,
                child: ColoredBox(
                  color: VonkyColors.group,
                  child: Stack(
                    children: [
                      if (!calm)
                        Opacity(
                          opacity: rise.value.clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(0, 60 * (1 - rise.value)),
                            child: const SplashPage(),
                          ),
                        ),
                      Center(
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            calm ? 0 : -height * 0.36 * lift.value,
                          ),
                          child: Opacity(
                            opacity: calm ? 1 : 1 - lift.value,
                            child: Transform.scale(
                              scale: calm ? 1 : 0.4 + 0.6 * pop.value,
                              child: const VonkyMark(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
