import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/choices.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/sub_page.dart';
import '../../core/widgets/toast.dart';
import '../../data/team_api.dart';
import 'member_sheet.dart';

/// For the admin: who is asking to join, and who is in the team.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  List<Person>? _people;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _run(AppScope.of(context).account!.people());
  }

  /// Shows the team a call gives back, or its problem.
  Future<void> _run(Future<TeamReply> call) async {
    final (problem, people) = await call;
    if (!mounted) return;
    if (problem != null) {
      Toast.problem(context, problem);
      return setState(() => _people ??= const []);
    }
    setState(() => _people = people);
  }

  Future<void> _answer(Person person) async {
    final account = AppScope.of(context).account!;
    final yes = await overTabs(
      () => showChoices<bool>(
        context,
        title: person.name,
        choices: const [
          (label: 'Let in', icon: CupertinoIcons.checkmark_alt, value: true),
          (label: 'Turn down', icon: CupertinoIcons.xmark, value: false),
        ],
      ),
    );
    if (yes == null) return;
    await _run(yes ? account.letIn(person.id) : account.takeOut(person.id));
  }

  Future<void> _open(Person person) async {
    final people = await showMember(context, person);
    if (people != null && mounted) setState(() => _people = people);
  }

  @override
  Widget build(BuildContext context) {
    final people = _people;
    final asking = [...?people?.where((p) => p.pending)];
    final inside = [...?people?.where((p) => !p.pending)];
    return SubPage(
      title: 'People',
      children: [
        if (people == null)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: CupertinoActivityIndicator(),
          ),
        if (asking.isNotEmpty)
          InfoGroup(
            title: 'Asking to join',
            rows: [
              for (final p in asking)
                InfoRow(label: p.name, value: p.email, onTap: () => _answer(p)),
            ],
          ),
        if (inside.isNotEmpty)
          InfoGroup(
            title: 'In the team',
            rows: [
              for (final p in inside)
                InfoRow(
                  label: p.name,
                  value: p.admin ? 'Admin' : 'Worker',
                  trailing: p.admin ? const SizedBox.shrink() : null,
                  onTap: p.admin ? null : () => _open(p),
                ),
            ],
          ),
        if (people != null && people.length < 2)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
            child: Text(
              'Nobody else yet. Share your team code.',
              style: TextStyle(fontSize: 15.5, color: VonkyColors.muted),
            ),
          ),
      ],
    );
  }
}
