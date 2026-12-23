import 'package:flutter/cupertino.dart';
import 'package:uikit_tab_bar/uikit_tab_bar.dart';

/// The tabs. SF Symbols on the iPhone's own bar, Cupertino icons elsewhere.
const appTabs = [
  UIKitTab(
    id: 'home',
    label: 'Cloths',
    icon: UIKitTabIcon.symbol('square.grid.2x2'),
    selectedIcon: UIKitTabIcon.symbol('square.grid.2x2.fill'),
    fallbackIcon: Icon(CupertinoIcons.square_grid_2x2),
  ),
  UIKitTab(
    id: 'you',
    label: 'You',
    icon: UIKitTabIcon.symbol('person.crop.circle'),
    selectedIcon: UIKitTabIcon.symbol('person.crop.circle.fill'),
    fallbackIcon: Icon(CupertinoIcons.person_crop_circle),
  ),
];

const tabIcons = {
  'home': (CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill),
  'you': (
    CupertinoIcons.person_crop_circle,
    CupertinoIcons.person_crop_circle_fill,
  ),
};

/// How many sheets and full-screen photos are open over the tabs. The
/// iPhone's bar is drawn above the app, so it is hidden while this is not 0.
final coveringTabs = ValueNotifier(0);

/// Opens something over the tabs and hides the bar until it closes.
Future<T?> overTabs<T>(Future<T?> Function() open) async {
  coveringTabs.value++;
  try {
    return await open();
  } finally {
    coveringTabs.value--;
  }
}
