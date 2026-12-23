import 'package:flutter/material.dart';

import '../core/brand/colors.dart';
import '../data/me.dart';
import '../data/team_api.dart';
import 'cells.dart';
import 'people_bits.dart';
import 'person_cell.dart';

/// The team as a table: people asking to join first, then everyone in.
class PeopleTable extends StatelessWidget {
  const PeopleTable({
    super.key,
    required this.people,
    required this.onLetIn,
    required this.onTurnDown,
    required this.onTakeOut,
    required this.onPerms,
    this.empty,
  });

  final List<Person> people;
  final ValueChanged<Person> onLetIn;
  final ValueChanged<Person> onTurnDown;
  final ValueChanged<Person> onTakeOut;
  final void Function(Person person, Set<String> perms) onPerms;

  /// Shown under the rows while the admin is alone in the team.
  final Widget? empty;

  Widget _tick(Person p, String perm) {
    final on = p.perms.contains(perm);
    return Expanded(
      flex: 2,
      child: Center(
        child: TickBox(
          on: on,
          locked: p.pending,
          label: '${permNames[perm]} for ${p.name}',
          onTap: () => onPerms(p, flipPerm(p.perms, perm, !on)),
        ),
      ),
    );
  }

  Widget _row(Person p) => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: VonkyColors.line, width: 0.5)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 7,
          child: PersonCell(name: p.name, email: p.email),
        ),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerLeft,
            child: RolePill(
              p.pending ? 'Asking to join' : (p.admin ? 'Admin' : 'Worker'),
              strong: p.admin,
            ),
          ),
        ),
        // An admin may do everything, so there is nothing to tick.
        if (p.admin)
          Expanded(
            flex: 18,
            child: Center(child: quietText('May do everything')),
          )
        else
          for (final perm in permColumns.keys) _tick(p, perm),
        SizedBox(
          width: 190,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (p.pending) ...[
                tableButton('Turn down', () => onTurnDown(p)),
                tableButton('Let in', () => onLetIn(p), strong: true),
              ] else if (!p.admin)
                tableButton('Take out', () => onTakeOut(p)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _heads(String person, String role, List<Widget> ticks) => Row(
    children: [
      Expanded(flex: 7, child: quietText(person)),
      Expanded(flex: 3, child: quietText(role)),
      ...ticks,
      const SizedBox(width: 190),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final order = [
      ...people.where((p) => p.pending),
      ...people.where((p) => !p.pending),
    ];
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: VonkyColors.line)),
          ),
          child: Column(
            children: [
              _heads('', '', [
                for (final g in permGroups.entries)
                  Expanded(
                    flex: 2 * g.value.length,
                    child: Center(child: tableText(g.key)),
                  ),
              ]),
              const SizedBox(height: 6),
              _heads('Person', 'Role', [
                for (final label in permColumns.values)
                  Expanded(flex: 2, child: Center(child: quietText(label))),
              ]),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [for (final p in order) _row(p), ?empty],
          ),
        ),
      ],
    );
  }
}
