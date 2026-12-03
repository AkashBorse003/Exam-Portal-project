import 'package:flutter/material.dart';

enum AlertKind { success, error, info }

/// Replacement for `Swal.fire(title, text, icon)`.
Future<void> showAlert(
  BuildContext context, {
  required String title,
  String message = '',
  AlertKind kind = AlertKind.info,
}) {
  final icon = switch (kind) {
    AlertKind.success => const Icon(Icons.check_circle, color: Colors.green, size: 48),
    AlertKind.error => const Icon(Icons.error, color: Colors.red, size: 48),
    AlertKind.info => const Icon(Icons.info, color: Colors.blue, size: 48),
  };
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: icon,
      title: Text(title, textAlign: TextAlign.center),
      content: message.isEmpty ? null : Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK')),
      ],
    ),
  );
}

/// Replacement for `Swal.fire({ showCancelButton: true, confirmButtonText })`.
/// Returns true when the user confirms.
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  String confirmText = 'OK',
  String cancelText = 'Cancel',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.info, color: Colors.blue, size: 48),
      title: Text(title, textAlign: TextAlign.center),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(cancelText)),
        FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(confirmText)),
      ],
    ),
  );
  return result ?? false;
}

/// Replacement for MatSnackBar.open(...)
void showSnack(BuildContext context, String message, {int seconds = 3}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(content: Text(message), duration: Duration(seconds: seconds)));
}
