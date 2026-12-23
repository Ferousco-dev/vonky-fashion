import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import 'buttons.dart';

/// Shown when a list has nothing in it yet: one line and one action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
  });

  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: VonkyColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, color: VonkyColors.muted),
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              MainButton(label: action!, onPressed: onAction),
            ],
          ],
        ),
      ),
    ),
  );
}
