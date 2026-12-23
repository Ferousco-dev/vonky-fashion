import 'package:flutter/widgets.dart';

import '../../app/tabs.dart';
import '../../core/widgets/buttons.dart';

/// The plus at the top of the home page. Apple's glass button is drawn
/// above the app, so it would show through the corner of a sheet. It steps
/// aside while a sheet or a photo is open.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: coveringTabs,
    builder: (context, covering, _) => Visibility(
      visible: covering == 0,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: GlassIconButton(
        symbol: 'plus',
        label: 'Add a cloth',
        prominent: true,
        onPressed: onPressed,
      ),
    ),
  );
}
