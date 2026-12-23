import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../data/team_api.dart';
import 'cells.dart';
import 'people_bits.dart';

/// "3 in the team, 1 asking to join".
String peopleCount(List<Person>? people) {
  if (people == null) return '';
  final asking = people.where((p) => p.pending).length;
  final inside = '${people.length - asking} in the team';
  return asking == 0 ? inside : '$inside, $asking asking to join';
}

/// A round face with the person's first letter, their name and email.
class PersonCell extends StatelessWidget {
  const PersonCell({super.key, required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      initial(name, size: 36),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: VonkyColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            quietText(email),
          ],
        ),
      ),
    ],
  );
}

/// The role in plain words. The admin's is dark, the rest are quiet.
class RolePill extends StatelessWidget {
  const RolePill(this.label, {super.key, this.strong = false});

  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) => Text(
    label,
    maxLines: 1,
    style: TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      color: strong ? VonkyColors.ink : VonkyColors.muted,
    ),
  );
}
