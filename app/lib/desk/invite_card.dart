import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../core/brand/colors.dart';
import 'copy_button.dart';

/// Shown while the admin is alone: the team code, one box per character,
/// and a button that copies it.
class InviteCard extends StatelessWidget {
  const InviteCard({super.key, required this.code});

  final String code;

  Widget _box(String char) => Container(
    width: 40,
    height: 48,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: VonkyColors.group,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      char,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: VonkyColors.ink,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final half = code.length ~/ 2;
    return Padding(
      padding: const EdgeInsets.only(top: 72),
      child: Column(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedUserAdd01,
            size: 32,
            color: VonkyColors.muted,
          ),
          const SizedBox(height: 14),
          Text(
            'Bring your team in',
            style: TextStyle(
              fontSize: 20,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w700,
              color: VonkyColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'They join with this code. You let them in here.',
            maxLines: 1,
            style: TextStyle(fontSize: 14.5, color: VonkyColors.muted),
          ),
          const SizedBox(height: 24),
          Semantics(
            label: 'Team code $code',
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < code.length; i++) ...[
                    // Grouped in two halves, so it is easy to read out.
                    if (i == half) const SizedBox(width: 14),
                    _box(code[i]),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CopyButton(text: code, label: 'Copy code', dark: true),
        ],
      ),
    );
  }
}
