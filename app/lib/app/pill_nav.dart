import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import 'tabs.dart';

/// The iPhone's floating tab bar, drawn plainly for the browser: a white
/// capsule low in the middle, the chosen tab on a soft capsule. No glass.
class PillNav extends StatelessWidget {
  const PillNav({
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
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(child: child),
        // Steps aside while a sheet or a full photo is open over the tabs.
        ValueListenableBuilder(
          valueListenable: coveringTabs,
          builder: (context, covering, bar) =>
              covering > 0 ? const SizedBox.shrink() : bar!,
          child: Positioned(
            left: 0,
            right: 0,
            bottom: bottom + 14,
            child: Center(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: VonkyColors.white,
                  shape: StadiumBorder(
                    side: BorderSide(color: VonkyColors.line, width: 0.5),
                  ),
                  shadows: [
                    BoxShadow(
                      color: VonkyColors.panelShadow,
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final tab in appTabs)
                        _Tab(
                          label: tab.label,
                          icons: tabIcons[tab.id]!,
                          active: tab.id == selected,
                          onTap: () => onSelected(tab.id),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icons,
    required this.active,
    required this.onTap,
  });

  final String label;
  final (IconData, IconData) icons;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: active ? VonkyColors.soft : null,
          shape: const StadiumBorder(),
        ),
        child: SizedBox(
          width: 104,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                active ? icons.$2 : icons.$1,
                size: 24,
                color: VonkyColors.ink,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: VonkyColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
