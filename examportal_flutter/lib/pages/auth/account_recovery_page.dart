import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_client.dart';
import '../../services/locator.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/nav_bar.dart';

class AccountRecoveryPage extends StatefulWidget {
  const AccountRecoveryPage({super.key});
  @override
  State<AccountRecoveryPage> createState() => _AccountRecoveryPageState();
}

class _AccountRecoveryPageState extends State<AccountRecoveryPage> {
  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  bool _resetMode = true;
  bool _otpSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose(); _otp.dispose(); _password.dispose(); super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      showSnack(context, success, seconds: 4);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, seconds: 5);
    } catch (e) {
      if (mounted) showSnack(context, 'Request failed: $e', seconds: 5);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendOtp() async {
    if (_email.text.trim().isEmpty) { showSnack(context, 'Enter your email address'); return; }
    await _run(() async {
      if (_resetMode) {
        await authService.requestPasswordReset(_email.text.trim());
      } else {
        await authService.requestEmailVerification(_email.text.trim());
      }
      if (mounted) setState(() => _otpSent = true);
    }, 'If the account is eligible, an OTP has been sent to your email.');
  }

  Future<void> _complete() async {
    if (_otp.text.trim().isEmpty) { showSnack(context, 'Enter the OTP'); return; }
    if (_resetMode && _password.text.length < 10) { showSnack(context, 'Password must be at least 10 characters'); return; }
    await _run(() async {
      if (_resetMode) {
        await authService.resetPassword(_email.text.trim(), _otp.text.trim(), _password.text);
      } else {
        await authService.verifyEmail(_email.text.trim(), _otp.text.trim());
      }
      if (mounted) context.go('/login');
    }, _resetMode ? 'Password updated successfully.' : 'Email verified successfully.');
  }

  @override
  Widget build(BuildContext context) => PageScaffold(
    background: const Color(0xFFE0E0E0),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480),
        child: Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Account Security', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Reset password')),
                ButtonSegment(value: false, label: Text('Verify email')),
              ],
              selected: {_resetMode},
              onSelectionChanged: (value) => setState(() { _resetMode = value.first; _otpSent = false; _otp.clear(); }),
            ),
            const SizedBox(height: 20),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email address', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            FilledButton(onPressed: _busy ? null : _sendOtp, child: Text(_otpSent ? 'Resend OTP' : 'Send OTP')),
            if (_otpSent) ...[
              const SizedBox(height: 12),
              TextField(controller: _otp, keyboardType: TextInputType.number, maxLength: 6,
                decoration: const InputDecoration(labelText: '6-digit OTP', border: OutlineInputBorder())),
              if (_resetMode) ...[
                const SizedBox(height: 12),
                TextField(controller: _password, obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password (minimum 10 characters)', border: OutlineInputBorder())),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _busy ? null : _complete, child: Text(_resetMode ? 'Reset password' : 'Verify email')),
            ],
            if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: Center(child: CircularProgressIndicator())),
            TextButton(onPressed: () => context.go('/login'), child: const Text('Back to login')),
          ],
        ))),
      ),
    )),
  );
}
