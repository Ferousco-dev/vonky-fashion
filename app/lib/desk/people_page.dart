import 'package:flutter/cupertino.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../core/layout/choices.dart';
import '../core/widgets/toast.dart';
import '../data/team_api.dart';
import 'copy_button.dart';
import 'invite_card.dart';
import 'people_table.dart';
import 'person_cell.dart';

/// For the admin, on a desktop: everyone in the team in one table. Tick
/// boxes set what each worker may do and save at once.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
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

  Future<void> _takeOut(Person person) async {
    final account = AppScope.of(context).account!;
    final sure = await showChoices<bool>(
      context,
      title: 'Take ${person.name} out of the team?',
      choices: const [
        (
          label: 'Take out',
          icon: CupertinoIcons.person_badge_minus,
          value: true,
        ),
      ],
    );
    if (sure == true) await _run(account.takeOut(person.id));
  }

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).account!;
    final code = account.me?.shopCode;
    final people = _people;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        28,
        MediaQuery.paddingOf(context).top + 14,
        28,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'People',
                style: TextStyle(
                  fontSize: 28,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.w900,
                  color: VonkyColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  peopleCount(people),
                  style: TextStyle(fontSize: 14, color: VonkyColors.muted),
                ),
              ),
              const Spacer(),
              if (code != null) CopyButton(text: code, label: 'Copy team code'),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: VonkyColors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: people == null
                  ? const SizedBox.expand()
                  : PeopleTable(
                      people: people,
                      onLetIn: (p) => _run(account.letIn(p.id)),
                      onTakeOut: _takeOut,
                      onTurnDown: (p) => _run(account.takeOut(p.id)),
                      onPerms: (p, perms) =>
                          _run(account.setPerms(p.id, perms)),
                      empty: people.length < 2 && code != null
                          ? InviteCard(code: code)
                          : null,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
