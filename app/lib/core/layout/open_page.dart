import 'package:flutter/cupertino.dart';

import 'wide.dart';

/// Opens [page] on top of where we are. Inside the right-hand pane of a
/// wide screen it stays in that pane; on a phone it covers the whole screen.
/// On a computer Esc closes it.
Future<T?> openPage<T>(
  BuildContext context,
  Widget page, {
  bool root = false,
}) => Navigator.of(context, rootNavigator: root).push(
  CupertinoPageRoute<T>(barrierDismissible: desktop, builder: (_) => page),
);
