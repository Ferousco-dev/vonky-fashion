import 'package:flutter/widgets.dart';

import '../../core/widgets/segments.dart';

/// Inches or centimetres for this set of measurements.
class UnitPicker extends StatelessWidget {
  const UnitPicker({super.key, required this.unit, required this.onChanged});

  final String unit;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
    child: Segments<String>(
      choices: const {'in': 'Inches', 'cm': 'Centimetres'},
      picked: unit,
      onPicked: onChanged,
    ),
  );
}
