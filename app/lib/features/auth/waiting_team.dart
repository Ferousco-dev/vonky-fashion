import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../core/widgets/toast.dart';
import '../../data/account.dart';
import '../../data/team_api.dart';

/// A team shown before you are in one: tap to go in, or to look again
/// while its admin has not answered yet.
class WaitingTeam extends StatelessWidget {
  const WaitingTeam({super.key, required this.team});

  final Team team;

  Future<void> _tap(BuildContext context) async {
    final account = AppScope.of(context).account!;
    final problem = team.pending
        ? await account.refresh()
        : await account.switchShop(team.id);
    if (!context.mounted) return;
    if (problem != null) return Toast.problem(context, problem);
    if (team.pending) Toast.done(context, 'Still waiting for the admin.');
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InfoGroup(
      flush: true,
      rows: [
        InfoRow(
          leading: const RowIcon(CupertinoIcons.person_2_fill),
          label: team.name,
          value: team.pending ? 'Waiting for the admin' : 'Go in',
          onTap: () => _tap(context),
        ),
      ],
    ),
  );
}
