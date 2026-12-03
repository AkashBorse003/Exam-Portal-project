import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'api_client.dart';

/// Port of Angular's LoginService.
///
/// Fix vs. the original: the Angular code wrote the token to localStorage in one
/// place and read it from sessionStorage in another. Here there is a single
/// source of truth (SharedPreferences) so login state is consistent.
class AuthService extends ChangeNotifier {
  AuthService(this._api);

  final ApiClient _api;
  static const _tokenKey = 'token';
  static const _userKey = 'userdata';

  SharedPreferences? _prefs;
  String? _token;
  AppUser? _user;

  String? get token => _token;
  AppUser? get user => _user;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  String get role => _user?.role ?? 'UNKNOWN_ROLE';

  /// Call once before runApp().
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs!.getString(_tokenKey);
    final u = _prefs!.getString(_userKey);
    if (u != null) {
      try {
        _user = AppUser.fromJson(jsonDecode(u) as Map<String, dynamic>);
      } catch (_) {
        _user = null;
      }
    }
    _api.token = _token;
  }

  /// POST /generate-token  -> { token: "..." }
  Future<String> generateToken(String username, String password) async {
    final data = await _api.post('/generate-token', {
      'username': username,
      'password': password,
    });
    return (data as Map<String, dynamic>)['token'].toString();
  }


  Future<void> requestEmailVerification(String email) async {
    await _api.post('/auth/email/otp', {'email': email});
  }

  Future<void> verifyEmail(String email, String otp) async {
    await _api.post('/auth/email/verify', {'email': email, 'otp': otp});
  }

  Future<void> requestPasswordReset(String email) async {
    await _api.post('/auth/password/forgot', {'email': email});
  }

  Future<void> resetPassword(String email, String otp, String newPassword) async {
    await _api.post('/auth/password/reset', {
      'email': email, 'otp': otp, 'newPassword': newPassword,
    });
  }

  /// Stores the token so that following requests are authenticated.
  Future<void> saveToken(String token) async {
    _token = token;
    _api.token = token;
    await _prefs?.setString(_tokenKey, token);
    notifyListeners();
  }

  /// GET /current-user
  Future<AppUser> fetchCurrentUser() async {
    final data = await _api.get('/current-user');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<void> setUser(AppUser user) async {
    _user = user;
    await _prefs?.setString(_userKey, jsonEncode(user.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _api.token = null;
    await _prefs?.remove(_tokenKey);
    await _prefs?.remove(_userKey);
    notifyListeners();
  }
}
