import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../core/widgets/toast.dart';
import '../../data/account.dart';
import '../../data/team_api.dart';
import 'team_sheet.dart';

/// Your teams: the one you are in, the others you can switch to, the ones
/// waiting for an admin, and the ways to join or start one.
class TeamRows extends StatelessWidget {
  const TeamRows({super.key, required this.me});

  final Me me;

  Future<void> _enter(BuildContext context, Team team) async {
    final scope = AppScope.of(context);
    if (team.pending) {
      // Looks again, in case the admin has just said yes.
      await scope.account!.refresh();
      if (context.mounted) Toast.done(context, 'Still waiting for the admin.');
      return;
    }
    if (scope.store.ledger.waitingCount > 0) {
      return Toast.problem(context, unsent);
    }
    final problem = await scope.account!.switchShop(team.id);
    if (problem != null && context.mounted) Toast.problem(context, problem);
  }

  @override
  Widget build(BuildContext context) => InfoGroup(
    title: 'Teams',
    rows: [
      for (final team in me.teams)
        InfoRow(
          leading: const RowIcon(CupertinoIcons.person_2_fill),
          label: team.name,
          value: team.id == me.shopId
              ? 'Here now'
              : team.pending
              ? 'Waiting for the admin'
              : 'Switch',
          trailing: team.id == me.shopId ? null : const SizedBox.shrink(),
          onTap: team.id == me.shopId ? null : () => _enter(context, team),
        ),
      InfoRow(
        leading: const RowIcon(CupertinoIcons.number),
        label: 'Join a team',
        value: 'With a code',
        onTap: () => showTeamSheet(context, join: true),
      ),
      InfoRow(
        leading: const RowIcon(CupertinoIcons.plus),
        label: 'Start a team',
        onTap: () => showTeamSheet(context, join: false),
      ),
    ],
  );
}
