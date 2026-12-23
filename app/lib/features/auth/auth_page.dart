import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/layout/wide.dart';
import '../../core/brand/mark.dart';
import '../../core/widgets/buttons.dart';
import '../../desk/desk_auth.dart';

/// The frame every sign-in and set-up page shares: the mark, a title, a
/// line under it, the form, one main button, and a spot for a problem.
/// It scrolls, and ends above the keyboard, so nothing typed is hidden.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.line,
    required this.children,
    required this.action,
    required this.onAction,
    this.busy = false,
    this.problem,
    this.below = const [],
  });

  final String title;
  final String line;
  final List<Widget> children;
  final String action;
  final VoidCallback? onAction;
  final bool busy;
  final String? problem;

  /// Quiet links under the button.
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    if (isWide(context) && desktop) {
      return DeskAuth(
        title: title,
        line: line,
        action: busy ? 'One moment' : action,
        onAction: busy ? null : onAction,
        problem: problem,
        below: below,
        children: children,
      );
    }
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: VonkyColors.group,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Narrow(
          width: 440,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(20, pad.top + 36, 20, pad.bottom + 24),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: VonkyMark(size: 52),
              ),
              const SizedBox(height: 26),
              Text(
                title,
                style: TextStyle(
                  fontSize: 32,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: VonkyColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                line,
                style: TextStyle(fontSize: 16, color: VonkyColors.muted),
              ),
              const SizedBox(height: 26),
              ...children,
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      problem!,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: VonkyColors.danger,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              MainButton(
                label: busy ? 'One moment' : action,
                onPressed: busy ? null : onAction,
              ),
              ...below,
            ],
          ),
        ),
      ),
    );
  }
}

/// A quiet text link under the main button.
class QuietLink extends StatelessWidget {
  const QuietLink(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: VonkyColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
