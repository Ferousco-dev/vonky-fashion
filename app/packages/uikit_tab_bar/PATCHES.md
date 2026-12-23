# Stokk changes to uikit_tab_bar

Copied from pub.dev uikit_tab_bar 0.5.1 (MIT licence, see LICENSE) so we can edit it.

- `lib/src/controller.dart`: `TickerMode.getValuesNotifier(context).value.enabled`
  replaced with `TickerMode.of(context)`, which Flutter 3.38 has.
- Removed `example/` and `doc/` to keep the repo small.
- `ios/.../UikitTabBarPlugin.swift`: Flutter 3.38 has no `...DoNotBlockGesture` policy, so it uses
  `...WaitUntilTouchesEnded`. Taps work; "minimize on scroll" may feel less smooth. Undo both
  patches when Flutter is upgraded.
