import 'package:flutter/widgets.dart';

import '../brand/colors.dart';
import '../widgets/info_group.dart';
import '../widgets/row_icon.dart';
import '../widgets/sheet_bar.dart';
import 'sheet.dart';

/// One thing to pick on a [showChoices] sheet.
typedef Choice<T> = ({String label, IconData icon, T value});

/// A short sheet with a few things to pick from. It stacks over whatever
/// is open. Gives the picked value, or null when it was closed.
Future<T?> showChoices<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
}) => showSheet<T>(
  context,
  snug: true,
  Builder(
    builder: (sheet) => ColoredBox(
      color: VonkyColors.group,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetBar(
            title: title,
            tick: false,
            onClose: () => Navigator.of(sheet).pop(),
          ),
          InfoGroup(
            rows: [
              for (final choice in choices)
                InfoRow(
                  leading: RowIcon(choice.icon),
                  label: choice.label,
                  onTap: () => Navigator.of(sheet).pop(choice.value),
                ),
            ],
          ),
        ],
      ),
    ),
  ),
);
