import 'package:flutter/material.dart';

import 'app.dart';
import 'services/locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await authService.init(); // restore the saved token + user
  apiClient.onUnauthorized = authService.logout; // expired session -> back to /login
  runApp(const ExamPortalApp());
}
