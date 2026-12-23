import 'package:flutter/cupertino.dart';

/// Opens [page] on top of where we are. Inside the right-hand pane of a
/// wide screen it stays in that pane; on a phone it covers the whole screen.
Future<T?> openPage<T>(
  BuildContext context,
  Widget page, {
  bool root = false,
}) => Navigator.of(
  context,
  rootNavigator: root,
).push(CupertinoPageRoute<T>(builder: (_) => page));
