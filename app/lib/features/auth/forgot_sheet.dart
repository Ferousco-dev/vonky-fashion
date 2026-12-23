import 'package:flutter/material.dart';

import '../../app/scope.dart';
import '../../core/layout/sheet.dart';
import '../../core/layout/wide.dart';
import '../../core/widgets/code_boxes.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/toast.dart';
import '../../desk/desk_auth.dart';
import 'auth_page.dart';
import 'forgot_phone.dart';

/// Opens the sheet for getting back into an account with an emailed code.
Future<void> showForgot(BuildContext context, {String email = ''}) {
  final page = ForgotSheet(email: email);
  if (!(isWide(context) && desktop)) return showSheet<void>(context, page);
  return Navigator.of(context).push<void>(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, fade, _, child) =>
          FadeTransition(opacity: fade, child: child),
    ),
  );
}

class ForgotSheet extends StatefulWidget {
  const ForgotSheet({super.key, required this.email});

  final String email;

  @override
  State<ForgotSheet> createState() => _ForgotSheetState();
}

class _ForgotSheetState extends State<ForgotSheet> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    String? missing;
    if (!_email.text.contains('@')) {
      missing = 'Add your email.';
    } else if (_sent && _code.text.length != 6) {
      missing = 'Type the 6 numbers from the email.';
    } else if (_sent && _password.text.length < 8) {
      missing = 'Use a password with at least 8 characters.';
    }
    if (missing != null) return setState(() => _problem = missing);
    setState(() {
      _busy = true;
      _problem = null;
    });
    final account = AppScope.of(context).account!;
    final problem = _sent
        ? await account.reset(_email.text, _code.text, _password.text)
        : await account.forgot(_email.text);
    if (!mounted) return;
    if (problem == null && _sent) {
      Navigator.of(context).pop();
      Toast.done(context, 'Password changed. Sign in with it.');
      return;
    }
    setState(() {
      _busy = false;
      _problem = problem;
      if (problem == null) _sent = true;
    });
  }

  String get _line => _sent
      ? 'If that email has an account, a code is on its way. '
            'It works for 10 minutes.'
      : 'We will email you a code.';

  String get _action =>
      _busy ? 'One moment' : (_sent ? 'Change password' : 'Send code');

  List<Widget> get _fields => [
    if (!_sent)
      Field(
        label: 'Email',
        controller: _email,
        keyboard: TextInputType.emailAddress,
        autofocus: widget.email.isEmpty,
        limit: 254,
        onSubmitted: (_) => _go(),
      )
    else ...[
      CodeBoxes(
        controller: _code,
        length: 6,
        digits: true,
        autofocus: true,
        label: 'Code from the email',
      ),
      const SizedBox(height: 20),
      Field(
        label: 'New password',
        hint: 'At least 8 characters',
        controller: _password,
        secret: true,
        limit: 200,
        onSubmitted: (_) => _go(),
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    // On a desktop it is a whole page, like signing in.
    if (isWide(context) && desktop) {
      return DeskAuth(
        title: _sent ? 'Check your email' : 'Forgot your password?',
        line: _line,
        action: _action,
        onAction: _busy ? null : _go,
        problem: _problem,
        below: [QuietLink('Back to sign in', onTap: Navigator.of(context).pop)],
        children: _fields,
      );
    }
    return ForgotPhone(
      line: _line,
      action: _action,
      onAction: _busy ? null : _go,
      problem: _problem,
      fields: _fields,
    );
  }
}
