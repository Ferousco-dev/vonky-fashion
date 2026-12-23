import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uikit_tab_bar/uikit_tab_bar.dart';

import '../core/brand/colors.dart';
import '../core/layout/steps_back.dart';
import '../features/home/home_screen.dart';
import '../features/you/you_screen.dart';
import '../core/layout/wide.dart';
import '../core/platform/plain.dart';
import '../desk/desk_shell.dart';
import 'flat_nav.dart';
import 'pill_nav.dart';
import 'tabs.dart';

/// The app's frame. On the iPhone it is Apple's own tab bar (Liquid Glass
/// on iOS 26+). Everywhere else it is a flat bar with no glass.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _bar = UIKitTabBarController();

  @override
  void initState() {
    super.initState();
    coveringTabs.addListener(_redraw);
  }

  @override
  void dispose() {
    coveringTabs.removeListener(_redraw);
    super.dispose();
  }

  void _redraw() => setState(() {});
  String _selected = appTabs.first.id;

  void _select(String id) => setState(() => _selected = id);

  @override
  Widget build(BuildContext context) {
    if (isWide(context) && desktop) return const DeskShell();
    final pages = StepsBack(
      child: Material(
        color: VonkyColors.group,
        child: IndexedStack(
          index: appTabs.indexWhere((t) => t.id == _selected),
          children: const [HomeScreen(), YouScreen()],
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light clock and battery over the dark theme, dark over the light.
      value: VonkyColors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: !plainLook
          ? UIKitTabScaffold(
              controller: _bar,
              tabBar: UIKitTabBar(
                tabs: appTabs,
                selectedId: _selected,
                hidden: coveringTabs.value > 0,
                onSelected: _select,
                controller: _bar,
                style: UIKitTabBarStyle(tintColor: VonkyColors.ink),
              ),
              body: pages,
            )
          // Android and the browser get the iPhone's floating bar, drawn plainly.
          : !isWide(context)
          ? PillNav(selected: _selected, onSelected: _select, child: pages)
          : FlatNav(selected: _selected, onSelected: _select, child: pages),
    );
  }
}
