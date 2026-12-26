import 'package:flutter/cupertino.dart';

import '../../app/pull_refresh.dart';
import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/format/numbers.dart';
import '../../core/layout/choices.dart';
import '../../core/layout/wide.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../desk/desk_profile.dart';
import 'edit_profile_sheet.dart';
import 'profile_head.dart';
import 'log_out_row.dart';
import 'shop_rows.dart';
import 'team_rows.dart';
import 'update_row.dart';

/// Your profile and your settings.
class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  static const _themes = {
    'auto': 'Automatic',
    'light': 'Light',
    'dark': 'Dark',
  };

  @override
  Widget build(BuildContext context) {
    final prefs = AppScope.of(context).prefs;
    final account = AppScope.of(context).account;
    final updates = AppScope.of(context).session?.updates;
    return Live(
      builder: (context, store) => ListenableBuilder(
        listenable: Listenable.merge([
          prefs.changed,
          account?.changed,
          updates?.available,
          updates?.install.stage,
          updates?.install.progress,
        ]),
        builder: (context, _) {
          final changes = prefs.changed.value;
          final me = account?.me;
          final line = plural(store.pieces().length, 'cloth', 'cloths');
          final groups = <Widget>[
            if (me?.shopId != null) ShopRows(me: me!),
            if (me != null) TeamRows(me: me),
            InfoGroup(
              title: 'Settings',
              rows: [
                InfoRow(
                  leading: const RowIcon(CupertinoIcons.moon_fill),
                  label: 'Theme',
                  value: _themes[prefs.theme],
                  onTap: () async {
                    final picked = await overTabs(
                      () => showChoices<String>(
                        context,
                        title: 'Theme',
                        choices: const [
                          (
                            label: 'Automatic',
                            icon: CupertinoIcons.circle_lefthalf_fill,
                            value: 'auto',
                          ),
                          (
                            label: 'Light',
                            icon: CupertinoIcons.sun_max_fill,
                            value: 'light',
                          ),
                          (
                            label: 'Dark',
                            icon: CupertinoIcons.moon_fill,
                            value: 'dark',
                          ),
                        ],
                      ),
                    );
                    if (picked != null) prefs.theme = picked;
                  },
                ),
                InfoRow(
                  leading: const RowIcon(CupertinoIcons.wand_rays),
                  label: 'Reduce motion',
                  trailing: AppSwitch(
                    value: prefs.reduceMotion,
                    label: 'Reduce motion',
                    onChanged: (on) => prefs.reduceMotion = on,
                  ),
                ),
                ...updateRows(context),
              ],
            ),
            if (me != null) LogOutRow(email: me.email),
          ];
          // On a desktop: you on the left, everything else on the right.
          if (isWide(context) && desktop) {
            return DeskProfile(line: line, groups: groups);
          }
          return PullRefresh(
            onRefresh: AppScope.of(context).session?.refresh,
            child: Narrow(
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  // Drawn again whenever the profile changes.
                  ProfileHead(
                    key: ValueKey(changes),
                    line: line,
                    onTap: () => showEditProfile(context),
                  ),
                  InfoGroup(
                    rows: [
                      InfoRow(
                        leading: const RowIcon(CupertinoIcons.pencil),
                        label: 'Edit profile',
                        onTap: () => showEditProfile(context),
                      ),
                    ],
                  ),
                  ...groups,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
