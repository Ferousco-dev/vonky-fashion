import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../core/brand/mark.dart';
import 'hover.dart';
import 'phone_card.dart';
import 'update_card.dart';

/// The desktop sidebar, in Lumo's manner: it is part of the window, not a
/// separate strip. The team at the top, the pages, and you at the bottom.
class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.selected,
    required this.admin,
    required this.onSelected,
  });

  final String selected;
  final bool admin;
  final ValueChanged<String> onSelected;

  Widget _row(String id, List<List<dynamic>> icon, String label) {
    final on = selected == id;
    return Padding(
      // A small gap, so rows never touch.
      padding: const EdgeInsets.only(bottom: 3),
      child: Hover(
        onTap: () => onSelected(id),
        chosen: on,
        child: SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                HugeIcon(
                  icon: icon,
                  size: 20,
                  strokeWidth: 1.6,
                  color: on ? VonkyColors.ink : VonkyColors.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: on ? VonkyColors.ink : VonkyColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = AppScope.of(context).account?.me;
    return SizedBox(
      width: 248,
      child: Padding(
        // The team sits right under the close, minimise and zoom buttons.
        padding: const EdgeInsets.fromLTRB(12, 38, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
              child: Row(
                children: [
                  VonkyMark(size: 30, color: VonkyColors.ink),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      me?.shopName ?? 'Vonky',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        letterSpacing: -0.4,
                        fontWeight: FontWeight.w900,
                        color: VonkyColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _row('customers', HugeIcons.strokeRoundedUserMultiple, 'Customers'),
            _row('cloths', HugeIcons.strokeRoundedShirt01, 'Cloths'),
            if (admin)
              _row('people', HugeIcons.strokeRoundedUserGroup, 'People'),
            const Spacer(),
            const PhoneCard(),
            const UpdateCard(),
            _row('you', HugeIcons.strokeRoundedUserCircle, me?.name ?? 'You'),
          ],
        ),
      ),
    );
  }
}
