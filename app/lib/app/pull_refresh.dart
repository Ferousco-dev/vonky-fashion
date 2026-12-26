import 'package:flutter/material.dart';

import '../core/brand/colors.dart';
import '../core/layout/wide.dart';

/// Drag the list in [child] down to read everything again now. On a
/// computer, or with nothing to refresh, it is just [child].
class PullRefresh extends StatelessWidget {
  const PullRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function()? onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    if (refresh == null || desktop) return child;
    return RefreshIndicator.adaptive(
      color: VonkyColors.ink,
      backgroundColor: VonkyColors.white,
      onRefresh: refresh,
      child: child,
    );
  }
}
