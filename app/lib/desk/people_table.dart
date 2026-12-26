import 'dart:math';

import 'package:flutter/material.dart';

import '../core/brand/colors.dart';
import '../data/me.dart';
import '../data/team_api.dart';
import 'people_bits.dart';
import 'people_heads.dart';
import 'person_cell.dart';
import 'side_scroll.dart';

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

  static const _leastTick = 53.0;
  static const _leastPerson = 180.0;

  /// The buttons at the end: two while somebody is asking to join.
  double get _buttons => people.any((p) => p.pending) ? 160 : 84;

  Widget _tick(Person p, String perm, double width) {
    final on = p.perms.contains(perm);
    return SizedBox(
      width: width,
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

  Widget _row(Person p, double tick) => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: VonkyColors.line, width: 0.5)),
    ),
    child: Row(
      children: [
        Expanded(
          child: PersonCell(name: p.name, email: p.email),
        ),
        SizedBox(
          width: roleWidth,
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
          SizedBox(
            width: tick * permColumns.length,
            child: Center(child: quietText('May do everything')),
          )
        else
          for (final perm in permColumns.keys) _tick(p, perm, tick),
        SizedBox(
          width: _buttons,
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
    final fixed = 32 + roleWidth + _buttons;
    final least = fixed + _leastPerson + _leastTick * permColumns.length;
    return SideScroll(
      width: least,
      child: LayoutBuilder(
        builder: (context, box) =>
            _table(max(_leastTick, (box.maxWidth - fixed) * 0.07)),
      ),
    );
  }

  Widget _table(double tick) {
    final order = [
      ...people.where((p) => p.pending),
      ...people.where((p) => !p.pending),
    ];
    return Column(
      children: [
        PeopleHeads(tick: tick, buttons: _buttons),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [for (final p in order) _row(p, tick), ?empty],
          ),
        ),
      ],
    );
  }
}
