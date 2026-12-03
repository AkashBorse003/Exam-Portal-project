import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Replaces Angular's HttpClient + AuthInterceptor + ngx-ui-loader:
///  - adds `Authorization: Bearer <token>` to every request when logged in
///  - counts in-flight requests so the app can show a global "Please Wait.." overlay
class ApiClient {
  final http.Client _client = http.Client();

  /// Set by AuthService after login / on app start.
  String? token;

  /// Called when the server rejects a request that carried a token (expired / invalid
  /// session). main.dart wires this to AuthService.logout so the router sends the
  /// user back to /login.
  VoidCallback? onUnauthorized;

  /// >0 while at least one request is in flight (drives the loading overlay).
  final ValueNotifier<int> pending = ValueNotifier<int>(0);

  Uri _uri(String path) => Uri.parse('${AppConfig.baseUrl}$path');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) => _send(() => _client.get(_uri(path), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) => _send(
      () => _client.post(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> put(String path, [Object? body]) => _send(
      () => _client.put(_uri(path), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> delete(String path) =>
      _send(() => _client.delete(_uri(path), headers: _headers));

  /// Downloads an authenticated binary response (PDF/XLSX) without JSON decoding.
  Future<Uint8List> downloadBytes(String path) async {
    pending.value++;
    try {
      final response = await _client.get(
        _uri(path),
        headers: {
          'Accept': 'application/pdf, application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode == 401 && token != null) onUnauthorized?.call();
        throw ApiException(
          response.body.isEmpty ? 'Download failed' : response.body,
          statusCode: response.statusCode,
        );
      }
      return response.bodyBytes;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Download error: $e');
    } finally {
      pending.value--;
    }
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    pending.value++;
    try {
      final res = await request();
      if (res.statusCode < 200 || res.statusCode >= 300) {
        if (res.statusCode == 401 && token != null) onUnauthorized?.call();
        throw ApiException(
          res.body.isEmpty ? 'Request failed' : res.body,
          statusCode: res.statusCode,
        );
      }
      if (res.body.isEmpty) return null;
      try {
        return jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        return res.body; // plain-text response
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Network error: $e');
    } finally {
      pending.value--;
    }
  }
}
