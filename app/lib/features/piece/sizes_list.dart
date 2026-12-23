import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/format/numbers.dart' hide money;
import '../../core/format/numbers.dart' as numbers show money;
import '../../core/layout/open_page.dart';
import '../../core/widgets/info_group.dart';
import '../measure/parts.dart';
import 'history_screen.dart';

/// The latest sizes of a cloth, and the way into its history.
class SizesList extends StatelessWidget {
  const SizesList({
    super.key,
    required this.garmentId,
    this.phone,
    this.amount,
  });

  final String garmentId;

  /// The client's phone number, shown when there is one.
  final String? phone;

  /// The amount agreed, shown when one was set.
  final int? amount;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final versions = scope.store.versions(garmentId);
    final money = scope.can('amounts') ? amount : null;
    if (!scope.can('see_sizes') || versions.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(32, 8, 32, 0),
        child: Text(
          !scope.can('see_sizes')
              ? 'You cannot see sizes in this team.'
              : scope.can('edit_sizes')
              ? 'No sizes yet. Tap the pen to add them.'
              : 'No sizes yet.',
          style: TextStyle(fontSize: 15.5, color: VonkyColors.muted),
        ),
      );
    }
    final latest = versions.first;
    return Column(
      children: [
        InfoGroup(
          rows: [
            for (final part in latest.values.entries)
              InfoRow(
                label: partLabel(part.key),
                value: '${size(part.value)} ${latest.unit}',
              ),
          ],
        ),
        InfoGroup(
          rows: [
            if (money != null)
              InfoRow(label: 'Amount agreed', value: numbers.money(money)),
            if (phone != null) InfoRow(label: 'Phone', value: phone),
            InfoRow(
              label: 'History',
              value: plural(versions.length, 'version', 'versions'),
              onTap: () => openPage<void>(
                context,
                HistoryScreen(garmentId: garmentId),
                root: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
