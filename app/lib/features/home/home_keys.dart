import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/radii.dart';

/// Keyboard shortcuts on the cloths page: Cmd or Ctrl with N for a new
/// cloth, with F to search.
class HomeKeys extends StatelessWidget {
  const HomeKeys({
    super.key,
    required this.onNew,
    required this.onSearch,
    required this.child,
  });

  /// Null when the person may not add cloths.
  final VoidCallback? onNew;
  final VoidCallback onSearch;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      for (final (meta, control) in [(true, false), (false, true)]) ...{
        SingleActivator(LogicalKeyboardKey.keyN, meta: meta, control: control):
            ?onNew,
        SingleActivator(LogicalKeyboardKey.keyF, meta: meta, control: control):
            onSearch,
      },
    },
    child: Focus(autofocus: true, child: child),
  );
}

/// The search box above the cloths.
class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.controller,
    required this.focus,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: CupertinoSearchTextField(
      controller: controller,
      focusNode: focus,
      placeholder: 'Search a name or a cloth',
      borderRadius: BorderRadius.circular(Radii.field),
      onChanged: (_) => onChanged(),
      style: TextStyle(
        fontFamily: 'Satoshi',
        fontSize: 16,
        color: VonkyColors.ink,
      ),
    ),
  );
}
