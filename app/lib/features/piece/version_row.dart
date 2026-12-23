import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/format/when.dart';
import '../../data/models.dart';
import 'diff.dart';

/// One saved version in a cloth's history: its number, when and where it
/// was saved, and what it changed.
class VersionRow extends StatelessWidget {
  const VersionRow({
    super.key,
    required this.number,
    required this.version,
    required this.parent,
    required this.here,
  });

  final int number;
  final Version version;
  final Version? parent;

  /// Saved on this device.
  final bool here;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Version $number',
              maxLines: 1,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: VonkyColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${when(version.createdAt)}, '
                '${here ? 'this device' : 'another device'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 14, color: VonkyColors.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          whatChanged(version, parent),
          style: TextStyle(fontSize: 14.5, color: VonkyColors.muted),
        ),
        if (version.note != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              version.note!,
              style: TextStyle(fontSize: 14.5, color: VonkyColors.ink),
            ),
          ),
      ],
    ),
  );
}
