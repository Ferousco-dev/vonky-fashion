import 'package:flutter/material.dart';

import '../brand/colors.dart';
import '../layout/wide.dart';
import 'buttons.dart';

/// A page in Apple's grouped style: back button, centred title, list.
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
    this.action,
  });

  final String title;
  final List<Widget> children;

  /// Pinned under the list, e.g. the Save button.
  final Widget? bottom;

  /// A button at the top right.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    // Lifts the bottom button above the keyboard.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // The first page in a pane has nothing to go back to.
    final canGoBack = Navigator.of(context).canPop();
    return Material(
      color: VonkyColors.group,
      child: Narrow(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                12 + pad.left,
                pad.top + 8,
                12 + pad.right,
                16,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: canGoBack
                        ? GlassIconButton(
                            symbol: 'chevron.left',
                            label: 'Back',
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: VonkyColors.ink,
                      ),
                    ),
                  ),
                  SizedBox(width: 44, height: 44, child: action),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(pad.left, 0, pad.right, 16),
                children: children,
              ),
            ),
            if (bottom != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16 + pad.left,
                  8,
                  16 + pad.right,
                  (keyboard > 0 ? keyboard : pad.bottom) + 12,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
