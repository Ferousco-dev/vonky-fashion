import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';

import '../brand/colors.dart';
import '../platform/plain.dart';

/// A small box asking for one line of text. The system's own alert on
/// iPhone, Google's dialog on Android. Gives the text, or null on Cancel.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String placeholder = '',
  String action = 'Add',
}) async {
  if (plainLook) return _plainAsk(context, title, placeholder, action);
  final result = await CNAlert.show<bool>(
    context: context,
    title: title,
    textFields: [CNAlertTextField(placeholder: placeholder)],
    actions: [
      const CNAlertAction(label: 'Cancel', value: false, isCancel: true),
      CNAlertAction(label: action, value: true, isDefault: true),
    ],
  );
  if (result?.value != true || result!.textFields.isEmpty) return null;
  return result.textFields.first.trim();
}

Future<String?> _plainAsk(
  BuildContext context,
  String title,
  String placeholder,
  String action,
) async {
  final text = TextEditingController();
  final words = TextStyle(color: VonkyColors.ink, fontWeight: FontWeight.w700);
  final typed = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: VonkyColors.white,
      surfaceTintColor: VonkyColors.white,
      title: Text(title, style: words.copyWith(fontSize: 20)),
      content: TextField(
        controller: text,
        autofocus: true,
        cursorColor: VonkyColors.ink,
        style: TextStyle(color: VonkyColors.ink),
        onSubmitted: (value) => Navigator.pop(context, value),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(color: VonkyColors.hint),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: VonkyColors.ink, width: 2),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: words),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, text.text),
          child: Text(action, style: words),
        ),
      ],
    ),
  );
  text.dispose();
  final trimmed = typed?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
