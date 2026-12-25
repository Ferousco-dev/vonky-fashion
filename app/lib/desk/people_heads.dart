import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../data/me.dart';
import 'cells.dart';
import 'people_bits.dart';

/// How wide the Role column is: "Asking to join" fits.
const roleWidth = 92.0;

/// The two lines of headings over the People table: what a switch is
/// about, then what it lets a worker do.
class PeopleHeads extends StatelessWidget {
  const PeopleHeads({super.key, required this.tick, required this.buttons});

  /// How wide each tick box's column is.
  final double tick;

  /// How wide the buttons at the end of a row are.
  final double buttons;

  Widget _line(String person, String role, List<Widget> ticks) => Row(
    children: [
      Expanded(child: quietText(person)),
      SizedBox(width: roleWidth, child: quietText(role)),
      ...ticks,
      SizedBox(width: buttons),
    ],
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: VonkyColors.line)),
    ),
    child: Column(
      children: [
        _line('', '', [
          for (final g in permGroups.entries)
            SizedBox(
              width: tick * g.value.length,
              child: Center(child: tableText(g.key)),
            ),
        ]),
        const SizedBox(height: 6),
        _line('Person', 'Role', [
          for (final label in permColumns.values)
            SizedBox(
              width: tick,
              child: Center(child: quietText(label)),
            ),
        ]),
      ],
    ),
  );
}
