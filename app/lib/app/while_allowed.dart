import 'package:flutter/widgets.dart';

import 'scope.dart';

/// Shows [child] only while the person [may] see it. If the admin takes
/// that away while it is open, it empties at once and closes itself.
class WhileAllowed extends StatefulWidget {
  const WhileAllowed({super.key, required this.may, required this.child});

  final bool Function(AppScope scope) may;
  final Widget child;

  @override
  State<WhileAllowed> createState() => _WhileAllowedState();
}

class _WhileAllowedState extends State<WhileAllowed> {
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    if (widget.may(AppScope.of(context))) return widget.child;
    if (!_closing) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    }
    return const SizedBox.shrink();
  }
}
