import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_client.dart';
import '../services/locator.dart';
import '../services/locator.dart';
import '../widgets/dialogs.dart';
import '../widgets/nav_bar.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _firstname = TextEditingController();
  final _lastname = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  List<TextEditingController> get _all =>
      [_username, _password, _firstname, _lastname, _email, _phone];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_username.text.trim().isEmpty) {
      showSnack(context, 'Username is required !!');
      return;
    }
    try {
      final data = await userService.addUser({
        'username': _username.text.trim(),
        'password': _password.text,
        'firstname': _firstname.text.trim(),
        'lastname': _lastname.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
      });
      var verificationSent = false;
      try {
        await authService.requestEmailVerification(_email.text.trim());
        verificationSent = true;
      } catch (_) {
        // Account creation remains successful even if SMTP is not configured yet.
      }
      if (!mounted) return;
      await showAlert(context,
          title: 'Successfully done !!',
          message: verificationSent
              ? 'Account created. A verification OTP has been sent to your email.'
              : 'Account created. Configure SMTP, then verify your email from Account Security.',
          kind: AlertKind.success);
      if (mounted) context.go(verificationSent ? '/account-security' : '/login');
    } on ApiException {
      if (mounted) showSnack(context, 'User Is Already Present !!', seconds: 5);
    }
  }

  void _reset() {
    for (final c in _all) {
      c.clear();
    }
  }

  Widget _field(TextEditingController c, String label, String hint,
      {bool obscure = false, TextInputType? type, bool last = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onSubmitted: last ? (_) => _submit() : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      background: const Color(0xFFE0E0E0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '--Register Here--',
                      style: TextStyle(color: Colors.green, fontSize: 35),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    _field(_username, 'UserName', 'UserName Must Be Unique'),
                    _field(_password, 'Password', 'password', obscure: true),
                    _field(_firstname, 'first Name', 'FirstName'),
                    _field(_lastname, 'Last Name', 'LastName'),
                    _field(_email, 'Email', 'Email', type: TextInputType.emailAddress),
                    _field(_phone, 'Phone Number', 'Phone', type: TextInputType.phone, last: true),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilledButton(onPressed: _submit, child: const Text('REGISTER')),
                        const SizedBox(width: 20),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF4081)),
                          onPressed: _reset,
                          child: const Text('RESET'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
