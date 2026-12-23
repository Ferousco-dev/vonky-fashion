import 'package:flutter/widgets.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../core/widgets/buttons.dart';
import '../features/you/edit_profile_sheet.dart';
import '../features/you/face.dart';

/// The You page on a desktop: your photo and name in a column on the
/// left, and the team and settings lists on the right.
class DeskProfile extends StatelessWidget {
  const DeskProfile({super.key, required this.line, required this.groups});

  /// The small line under the name, such as "2 cloths".
  final String line;
  final List<Widget> groups;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final me = scope.account?.me;
    final name = scope.prefs.name.isEmpty ? (me?.name ?? '') : scope.prefs.name;
    final quiet = TextStyle(fontSize: 14, color: VonkyColors.muted);
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 300,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 8, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VonkyColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Face(photoId: scope.prefs.photoId, name: name),
                    const SizedBox(height: 16),
                    Text(
                      name.isEmpty ? 'Add your name' : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        color: VonkyColors.ink,
                      ),
                    ),
                    if (me != null) ...[
                      const SizedBox(height: 4),
                      Text(me.email, maxLines: 1, style: quiet),
                    ],
                    const SizedBox(height: 4),
                    Text(line, style: quiet),
                    const SizedBox(height: 18),
                    MainButton(
                      label: 'Edit profile',
                      onPressed: () => showEditProfile(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(right: 12, bottom: 40),
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(children: groups),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
