import 'package:flutter/material.dart';

import '../core/brand/colors.dart';
import 'tabs.dart';

/// Google-style tabs for Android and desktop: a bar along the bottom on a
/// phone, a column down the left on a wide screen. No glass.
class FlatNav extends StatelessWidget {
  const FlatNav({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.child,
  });

  final String selected;
  final ValueChanged<String> onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final items = [
      for (final tab in appTabs)
        _Item(
          label: tab.label,
          icons: plainTabIcons[tab.id]!,
          active: tab.id == selected,
          wide: wide,
          onTap: () => onSelected(tab.id),
        ),
    ];
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: VonkyColors.white,
      child: wide
          ? Row(
              children: [
                SizedBox(
                  width: 88,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 44),
                    child: Column(children: items),
                  ),
                ),
                ColoredBox(
                  color: VonkyColors.line,
                  child: SizedBox(width: 0.5, height: double.infinity),
                ),
                Expanded(child: child),
              ],
            )
          : Column(
              children: [
                Expanded(child: child),
                ColoredBox(
                  color: VonkyColors.line,
                  child: SizedBox(height: 0.5, width: double.infinity),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: Row(
                    children: [for (final i in items) Expanded(child: i)],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.icons,
    required this.active,
    required this.wide,
    required this.onTap,
  });

  final String label;
  final (IconData, IconData) icons;
  final bool active;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colour = active ? VonkyColors.ink : VonkyColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: wide ? 12 : 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Google's tab: the chosen one sits on a soft pill.
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: active ? VonkyColors.soft : null,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Icon(
                    active ? icons.$2 : icons.$1,
                    size: 24,
                    color: colour,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: colour,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tabs' pictures in Google's icon set: outlined, and filled when chosen.
const plainTabIcons = {
  'home': (Icons.grid_view_outlined, Icons.grid_view_rounded),
  'you': (Icons.person_outline_rounded, Icons.person_rounded),
};
