import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/layout/choices.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../core/widgets/toast.dart';

/// Log out, the last thing on the You page. It asks once, plainly.
class LogOutRow extends StatelessWidget {
  const LogOutRow({super.key, required this.email});

  final String email;

  Future<void> _logOut(BuildContext context) async {
    final scope = AppScope.of(context);
    final sure = await overTabs(
      () => showChoices<bool>(
        context,
        title: 'Are you sure you want to log out?',
        choices: const [
          (
            label: 'Log out',
            icon: CupertinoIcons.square_arrow_right,
            value: true,
          ),
        ],
      ),
    );
    if (sure != true) return;
    final problem = await scope.session!.logOut();
    if (problem != null && context.mounted) Toast.problem(context, problem);
  }

  @override
  Widget build(BuildContext context) => InfoGroup(
    rows: [
      InfoRow(
        leading: const RowIcon(CupertinoIcons.square_arrow_right),
        label: 'Log out',
        value: email,
        onTap: () => _logOut(context),
      ),
    ],
  );
}
