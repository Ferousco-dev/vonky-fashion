import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/widgets/code_boxes.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../data/account.dart';
import 'auth_page.dart';
import 'waiting_team.dart';

/// After signing in with no shop yet: start one as its admin, or join one
/// as a worker with its group code.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _name = TextEditingController();
  final _code = TextEditingController();

  /// Null until a side is picked; then true for admin, false for worker.
  bool? _admin;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  void _pick(bool? admin) => setState(() {
    _admin = admin;
    _problem = null;
  });

  Future<void> _go() async {
    if (_busy) return;
    final admin = _admin!;
    final missing = admin
        ? (_name.text.trim().isEmpty ? 'Give the shop a name.' : null)
        : (_code.text.length != 8 ? 'Type all 8 characters.' : null);
    if (missing != null) return setState(() => _problem = missing);
    setState(() {
      _busy = true;
      _problem = null;
    });
    final account = AppScope.of(context).account!;
    final problem = admin
        ? await account.startShop(_name.text)
        : await account.joinShop(_code.text);
    if (mounted) {
      setState(() {
        _busy = false;
        _problem = problem;
        // Asked to join: back to the first page, where the request shows.
        if (problem == null) _admin = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final first = scope.account!.me?.name.split(' ').first ?? '';
    final admin = _admin;
    final out = QuietLink('Log out', onTap: () => scope.session!.logOut());
    if (admin == null) {
      return AuthPage(
        title: first.isEmpty ? 'Your shop' : 'Hello, $first',
        line: 'How are you joining?',
        action: 'Start a shop',
        onAction: () => _pick(true),
        below: [out],
        children: [
          for (final team in scope.account!.me?.teams ?? const <Team>[])
            WaitingTeam(team: team),
          InfoGroup(
            flush: true,
            rows: [
              InfoRow(
                leading: const RowIcon(CupertinoIcons.briefcase_fill),
                label: 'As the admin',
                value: 'Start a shop',
                onTap: () => _pick(true),
              ),
              InfoRow(
                leading: const RowIcon(CupertinoIcons.person_2_fill),
                label: 'As a worker',
                value: 'I have a code',
                onTap: () => _pick(false),
              ),
            ],
          ),
        ],
      );
    }
    return AuthPage(
      title: admin ? 'Name your shop' : 'Join your shop',
      line: admin
          ? 'You can change it later. Workers join with a code you get next.'
          : 'Ask your admin for the group code. It is on their You page.',
      action: admin ? 'Start shop' : 'Join shop',
      onAction: _go,
      busy: _busy,
      problem: _problem,
      below: [QuietLink('Back', onTap: () => _pick(null))],
      children: [
        if (admin)
          Field(
            label: 'Shop name',
            hint: 'Vonky Fashion',
            controller: _name,
            autofocus: true,
            limit: 60,
            onSubmitted: (_) => _go(),
          )
        else
          CodeBoxes(
            controller: _code,
            length: 8,
            autofocus: true,
            label: 'Group code',
          ),
      ],
    );
  }
}
