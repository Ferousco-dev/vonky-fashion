import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/brand/colors.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/segments.dart';

const ageGroups = {'child': 'Child', 'teen': 'Teen', 'adult': 'Adult'};

/// Child, teen or adult. Not the person's real age.
class AgePicker extends StatelessWidget {
  const AgePicker({super.key, required this.age, required this.onChanged});

  final String age;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Age group',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: VonkyColors.ink,
        ),
      ),
      const SizedBox(height: 6),
      Segments<String>(choices: ageGroups, picked: age, onPicked: onChanged),
    ],
  );
}

/// The customer's phone number. Digits, spaces and a plus only.
Widget phoneField(TextEditingController controller) => Field(
  label: 'Phone number (optional)',
  hint: '0801 234 5678',
  controller: controller,
  keyboard: TextInputType.phone,
  formatters: [FilteringTextInputFormatter.allow(RegExp('[0-9+ ]'))],
  limit: 20,
);

/// The amount agreed, in whole naira.
Widget amountField(TextEditingController controller) => Field(
  label: 'Amount agreed (optional)',
  hint: '\u20A625,000',
  controller: controller,
  keyboard: TextInputType.number,
  formatters: [FilteringTextInputFormatter.digitsOnly],
  limit: 10,
);
