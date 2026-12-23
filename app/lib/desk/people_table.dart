import 'package:flutter/material.dart';

import '../core/brand/colors.dart';
import '../data/team_api.dart';
import 'people_bits.dart';
import 'person_cell.dart';

/// What a worker may do, as short column headings.
const _columns = {
  'see_sizes': 'See sizes',
  'edit_sizes': 'Change sizes',
  'add_cloths': 'Add cloths',
  'amounts': 'Prices',
  'receipts': 'Receipts',
};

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
          label: '${_columns[perm]} for ${p.name}',
          onTap: () => onPerms(
            p,
            on ? ({...p.perms}..remove(perm)) : {...p.perms, perm},
          ),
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
            flex: 10,
            child: Center(child: quietText('May do everything')),
          )
        else
          for (final perm in _columns.keys) _tick(p, perm),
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
          child: Row(
            children: [
              Expanded(flex: 7, child: quietText('Person')),
              Expanded(flex: 3, child: quietText('Role')),
              for (final label in _columns.values)
                Expanded(flex: 2, child: Center(child: quietText(label))),
              const SizedBox(width: 190),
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
