import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';

import '../brand/colors.dart';
import '../platform/plain.dart';

/// A switch in the brand's black: Apple's own on iPhone, Google's on
/// Android.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    child: plainLook
        ? Semantics(
            label: label,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: VonkyColors.white,
              activeTrackColor: VonkyColors.ink,
              inactiveThumbColor: VonkyColors.muted,
              inactiveTrackColor: VonkyColors.soft,
              trackOutlineColor: WidgetStatePropertyAll(VonkyColors.line),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )
        : CNSwitch(
            value: value,
            color: VonkyColors.ink,
            semanticLabel: label,
            onChanged: onChanged,
          ),
  );
}
