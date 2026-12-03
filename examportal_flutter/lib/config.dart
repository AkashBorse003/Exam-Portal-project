import 'package:flutter/foundation.dart';

/// Backend base URL (the Spring Boot server the Angular app called on :8080).
///
/// Override at build/run time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
///
/// Defaults:
///  - Android emulator -> 10.0.2.2 (the emulator's alias for your computer's localhost)
///  - everything else (web, desktop, iOS simulator) -> localhost
class AppConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.203.19.172:8080';
    }
    return 'http://localhost:8080';
  }
}
