import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/widgets/busy_button.dart';
import 'package:reading_tracker/features/account/auth_model.dart';
import 'package:reading_tracker/features/account/password_field.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  String? _serverError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final text = (v ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    return (v ?? '').length < 8 ? 'At least 8 characters' : null;
  }

  Future<void> _login() async {
    if (_busy) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    setState(() {
      _busy = true;
      _serverError = null;
    });
    final auth = context.read<AuthModel>();
    final shelf = context.read<ShelfModel>();
    try {
      await auth.login(_email.text.trim().toLowerCase(), _password.text);
      shelf.clear();
      await shelf.load();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _serverError = switch (e) {
          UnauthorizedException() => 'Wrong email or password',
          _ => 'Could not sign in, try again',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _serverError;
    final expired = context.select<AuthModel, bool>((a) => a.expired);
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (expired)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Your session expired. Please sign in again.',
                      ),
                    ),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: _password,
                    validator: _validatePassword,
                    onSubmitted: _login,
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  BusyButton(busy: _busy, label: 'Sign in', onPressed: _login),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
