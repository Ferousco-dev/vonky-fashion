import 'package:flutter/widgets.dart';

import '../brand/colors.dart';

/// The small round icon at the start of a row.
class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(color: VonkyColors.ink, shape: BoxShape.circle),
    child: Icon(icon, size: 16, color: VonkyColors.white),
  );
}
