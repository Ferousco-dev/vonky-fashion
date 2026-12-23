import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/choices.dart';
import '../../core/layout/sheet.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/sheet_bar.dart';
import '../../core/widgets/toast.dart';
import '../../data/account.dart';
import '../../data/me.dart';
import '../../data/team_api.dart';

/// Opens what one worker may do. Gives back the team as it is afterwards,
/// or null when nothing changed.
Future<List<Person>?> showMember(BuildContext context, Person person) =>
    overTabs(
      () => showSheet<List<Person>>(
        context,
        snug: true,
        _MemberSheet(person: person),
      ),
    );

class _MemberSheet extends StatefulWidget {
  const _MemberSheet({required this.person});

  final Person person;

  @override
  State<_MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends State<_MemberSheet> {
  late var _perms = {...widget.person.perms};
  List<Person>? _team;

  /// Each switch saves as it is flicked. There is no Save button.
  Future<void> _set(String perm, bool on) async {
    final before = _perms;
    setState(() => _perms = flipPerm(_perms, perm, on));
    final (problem, team) = await AppScope.of(
      context,
    ).account!.setPerms(widget.person.id, _perms);
    if (!mounted) return;
    if (problem == null) return setState(() => _team = team);
    setState(() => _perms = before);
    Toast.problem(context, problem);
  }

  Future<void> _remove() async {
    final account = AppScope.of(context).account!;
    final sure = await showChoices<bool>(
      context,
      title: 'Take ${widget.person.name} out of the team?',
      choices: const [
        (
          label: 'Take out',
          icon: CupertinoIcons.person_badge_minus,
          value: true,
        ),
      ],
    );
    if (sure != true) return;
    final (problem, team) = await account.takeOut(widget.person.id);
    if (!mounted) return;
    if (problem != null) return Toast.problem(context, problem);
    Navigator.of(context).pop(team);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: VonkyColors.group,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetBar(
          title: widget.person.name,
          tick: false,
          onClose: () => Navigator.of(context).pop(_team),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final group in permGroups.entries)
                InfoGroup(
                  title: group.key,
                  rows: [
                    for (final perm in group.value)
                      InfoRow(
                        label: permNames[perm]!,
                        trailing: AppSwitch(
                          value: _perms.contains(perm),
                          label: permNames[perm]!,
                          onChanged: (on) => _set(perm, on),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        InfoGroup(
          rows: [
            InfoRow(
              label: 'Take out of the team',
              danger: true,
              trailing: const SizedBox.shrink(),
              onTap: _remove,
            ),
          ],
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
      ],
    ),
  );
}
