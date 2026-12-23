import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/sheet_bar.dart';

/// Forgot password as a sheet, the way a phone shows it.
class ForgotPhone extends StatelessWidget {
  const ForgotPhone({
    super.key,
    required this.line,
    required this.action,
    required this.onAction,
    required this.fields,
    this.problem,
  });

  final String line;
  final String action;
  final VoidCallback? onAction;
  final List<Widget> fields;
  final String? problem;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: VonkyColors.group,
    child: Column(
      children: [
        SheetBar(
          title: 'New password',
          tick: false,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                line,
                style: TextStyle(fontSize: 15.5, color: VonkyColors.muted),
              ),
              const SizedBox(height: 18),
              ...fields,
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    problem!,
                    style: TextStyle(fontSize: 14.5, color: VonkyColors.danger),
                  ),
                ),
              const SizedBox(height: 22),
              MainButton(label: action, onPressed: onAction),
            ],
          ),
        ),
      ],
    ),
  );
}
