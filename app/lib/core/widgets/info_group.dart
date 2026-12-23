import '../brand/radii.dart';
import 'package:flutter/cupertino.dart';

import '../brand/colors.dart';

/// Apple's inset grouped list: a white rounded card of rows.
class InfoGroup extends StatelessWidget {
  const InfoGroup({
    super.key,
    required this.rows,
    this.title,
    this.flush = false,
  });

  final List<Widget> rows;
  final String? title;

  final bool flush;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(flush ? 0 : 16, 0, flush ? 0 : 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text(
              title!.toUpperCase(),
              style: TextStyle(
                fontSize: 12.5,
                letterSpacing: 0.3,
                color: VonkyColors.muted,
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: VonkyColors.white,
            borderRadius: BorderRadius.circular(Radii.card),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: SizedBox(
                      height: 0.5,
                      width: double.infinity,
                      child: ColoredBox(color: VonkyColors.line),
                    ),
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// One row: SF-style icon, label, an optional value or control at the end.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    this.icon,
    this.leading,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.strong = false,
  });

  final IconData? icon;

  final Widget? leading;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  final bool strong;

  /// The value, any control, and the arrow, kept against the right edge.
  Widget _end() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (value != null)
        Flexible(
          child: Text(
            value!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15.5, color: VonkyColors.muted),
          ),
        ),
      ?trailing,
      if (onTap != null && trailing == null && !danger) ...[
        const SizedBox(width: 6),
        Icon(CupertinoIcons.chevron_right, size: 15, color: VonkyColors.hint),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final colour = danger ? VonkyColors.danger : VonkyColors.ink;
    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (leading != null || icon != null) ...[
                leading ?? Icon(icon, size: 21, color: colour),
                const SizedBox(width: 15),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                    color: colour,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 190),
                child: _end(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
