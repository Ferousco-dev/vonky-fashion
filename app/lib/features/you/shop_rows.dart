import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/layout/open_page.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../core/widgets/toast.dart';
import '../../data/account.dart';
import '../team/team_screen.dart';
import 'shop_name_sheet.dart';

/// The group code as people read it out: two groups of four.
String spacedCode(String code) =>
    code.length == 8 ? '${code.substring(0, 4)} ${code.substring(4)}' : code;

/// The team you are in: its name, its code and your role.
class ShopRows extends StatelessWidget {
  const ShopRows({super.key, required this.me});

  final Me me;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      InfoGroup(
        title: 'This team',
        rows: [
          InfoRow(
            leading: const RowIcon(CupertinoIcons.briefcase_fill),
            label: 'Name',
            value: me.shopName,
            onTap: me.admin ? () => showShopName(context, me.shopName!) : null,
          ),
          InfoRow(
            leading: const RowIcon(CupertinoIcons.number),
            label: 'Team code',
            value: spacedCode(me.shopCode ?? ''),
            trailing: null,
            onTap: () {
              Clipboard.setData(ClipboardData(text: me.shopCode ?? ''));
              Toast.done(context, 'Code copied');
            },
          ),
          InfoRow(
            leading: const RowIcon(CupertinoIcons.person_fill),
            label: 'You are',
            value: me.admin ? 'Admin' : 'Worker',
          ),
          if (me.admin)
            InfoRow(
              leading: const RowIcon(CupertinoIcons.person_3_fill),
              label: 'People',
              value: 'Requests and permissions',
              onTap: () => openPage<void>(context, const TeamScreen()),
            ),
        ],
      ),
    ],
  );
}
