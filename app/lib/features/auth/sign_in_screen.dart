import 'package:flutter/material.dart';

import '../../app/scope.dart';
import '../../core/widgets/field.dart';
import 'auth_page.dart';
import 'forgot_sheet.dart';

/// Sign in, or make an account. One page that switches between the two.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _fresh = false;
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// What is wrong with the form, checked here before asking the server.
  String? get _missing {
    if (_fresh && _name.text.trim().isEmpty) return 'Add your name.';
    if (!_email.text.contains('@')) return 'Add your email.';
    if (_fresh && _password.text.length < 8) {
      return 'Use a password with at least 8 characters.';
    }
    if (_password.text.isEmpty) return 'Add your password.';
    return null;
  }

  Future<void> _go() async {
    if (_busy) return;
    final missing = _missing;
    if (missing != null) return setState(() => _problem = missing);
    setState(() {
      _busy = true;
      _problem = null;
    });
    final account = AppScope.of(context).account!;
    final problem = _fresh
        ? await account.signUp(_name.text, _email.text, _password.text)
        : await account.signIn(_email.text, _password.text);
    // On success the app moves on by itself and this page is gone.
    if (mounted) {
      setState(() {
        _busy = false;
        _problem = problem;
      });
    }
  }

  void _switch() => setState(() {
    _fresh = !_fresh;
    _problem = null;
  });

  @override
  Widget build(BuildContext context) => AutofillGroup(
    child: AuthPage(
      title: _fresh ? 'Create your account' : 'Welcome back',
      line: _fresh
          ? 'Your cloths and sizes, safe on every device.'
          : 'Sign in to your shop.',
      action: _fresh ? 'Create account' : 'Sign in',
      onAction: _go,
      busy: _busy,
      problem: _problem,
      below: [
        QuietLink(
          _fresh ? 'I already have an account' : 'Create an account',
          onTap: _switch,
        ),
        if (!_fresh)
          QuietLink(
            'Forgot password?',
            onTap: () => showForgot(context, email: _email.text),
          ),
      ],
      children: [
        if (_fresh) ...[
          Field(
            label: 'Your name',
            hint: 'Ada Obi',
            controller: _name,
            limit: 60,
            fill: const [AutofillHints.name],
          ),
          const SizedBox(height: 16),
        ],
        Field(
          label: 'Email',
          hint: 'you@example.com',
          controller: _email,
          keyboard: TextInputType.emailAddress,
          limit: 254,
          fill: const [AutofillHints.email],
        ),
        const SizedBox(height: 16),
        Field(
          label: 'Password',
          hint: _fresh ? 'At least 8 characters' : null,
          controller: _password,
          secret: true,
          limit: 200,
          fill: [_fresh ? AutofillHints.newPassword : AutofillHints.password],
          onSubmitted: (_) => _go(),
        ),
      ],
    ),
  );
}
