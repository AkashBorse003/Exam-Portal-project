import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/api_client.dart';
import '../services/locator.dart';
import '../widgets/dialogs.dart';
import '../widgets/nav_bar.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_username.text.trim().isEmpty) {
      showSnack(context, 'UserName is Required !!', seconds: 2);
      return;
    }
    if (_password.text.trim().isEmpty) {
      showSnack(context, 'Password is Required !!', seconds: 2);
      return; // (the Angular version forgot this return)
    }

    try {
      // 1) request to the server to generate a token
      final token = await authService.generateToken(_username.text.trim(), _password.text);
      await authService.saveToken(token);

      // 2) load the current user, then redirect by role
      final user = await authService.fetchCurrentUser();
      await authService.setUser(user);

      if (!mounted) return;
      switch (user.role) {
        case 'ADMIN':
          context.go('/admin');
        case 'Normal':
          context.go('/user-dashboard/0');
        default:
          await authService.logout();
          if (mounted) context.go('/');
      }
    } on ApiException {
      await authService.logout();
      if (mounted) showSnack(context, 'Invalid Details!! Try Again');
    }
  }

  void _reset() {
    _username.clear();
    _password.clear();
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
                    Image.asset('assets/loginlogo.png', width: 120, height: 120),
                    const SizedBox(height: 16),
                    const Text(
                      '--Login Here--',
                      style: TextStyle(color: Colors.green, fontSize: 35),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _username,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'UserName',
                        hintText: 'Valid UserName',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        hintText: 'password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/account-security'),
                        child: const Text('Forgot password / Verify email?'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilledButton(onPressed: _submit, child: const Text('LOGIN')),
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
