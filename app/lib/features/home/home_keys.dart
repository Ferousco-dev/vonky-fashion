import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/brand/colors.dart';
import '../../core/brand/radii.dart';

/// Keyboard shortcuts for a page of cloths or customers: Ctrl (Cmd on a
/// Mac) with N for a new cloth, with F to search. They work wherever the
/// typing cursor is, but only while this page is the one showing.
class HomeKeys extends StatefulWidget {
  const HomeKeys({
    super.key,
    this.onNew,
    required this.onSearch,
    required this.child,
  });

  /// Null when the person may not add cloths.
  final VoidCallback? onNew;
  final VoidCallback onSearch;
  final Widget child;

  @override
  State<HomeKeys> createState() => _HomeKeysState();
}

class _HomeKeysState extends State<HomeKeys> {
  ModalRoute<Object?>? _route;
  bool _showing = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_press);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _showing = Visibility.of(context);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_press);
    super.dispose();
  }

  bool _press(KeyEvent event) {
    if (!_showing || !(_route?.isCurrent ?? true)) return false;
    final apple = {
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }.contains(defaultTargetPlatform);
    bool pressed(LogicalKeyboardKey key) => SingleActivator(
      key,
      meta: apple,
      control: !apple,
      includeRepeats: false,
    ).accepts(event, HardwareKeyboard.instance);
    final act = pressed(LogicalKeyboardKey.keyN)
        ? widget.onNew
        : pressed(LogicalKeyboardKey.keyF)
        ? widget.onSearch
        : null;
    act?.call();
    return act != null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
