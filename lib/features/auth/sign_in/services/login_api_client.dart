import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../session/auth_session.dart';
import '../../session/auth_session_parser.dart';

enum LoginFailureKind {
  unauthorized,
  unverifiedEmail,
  timeout,
  network,
  unexpected,
  unreadable,
}

class LoginApiException implements Exception {
  const LoginApiException(this.kind, {this.code});

  final LoginFailureKind kind;

  /// Machine-readable backend code, when one was safely parsed. Never the
  /// human-readable backend message.
  final String? code;

  bool get isEmailNotVerified => kind == LoginFailureKind.unverifiedEmail;
}

class LoginApiClient {
  LoginApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    DateTime Function()? clock,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       _clock = clock ?? DateTime.now;

  static final Uri endpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/login',
  );

  static const String emailNotVerifiedCode = 'email_not_verified';

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;
  final DateTime Function() _clock;

  Future<AuthSession> login(String email, String password) async {
    final request = http.Request('POST', endpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode({'email': email.trim(), 'password': password});

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 200) {
        return parseSuccessResponse(response.body, now: _clock());
      }
      final code = _errorCode(response.body);
      if (code == emailNotVerifiedCode) {
        throw LoginApiException(LoginFailureKind.unverifiedEmail, code: code);
      }
      if (response.statusCode == 401) {
        // Do not infer redirects or expose backend response text to the user.
        throw const LoginApiException(LoginFailureKind.unauthorized);
      }
      throw const LoginApiException(LoginFailureKind.unexpected);
    } on TimeoutException {
      throw const LoginApiException(LoginFailureKind.timeout);
    } on LoginApiException {
      rethrow;
    } catch (_) {
      throw const LoginApiException(LoginFailureKind.network);
    }
  }

  static String? _errorCode(Object? responseBody) {
    final decoded = AuthSessionParser.decodeJsonObject(responseBody);
    if (decoded is! Map) return null;
    final code = decoded['code'];
    if (code is! String) return null;
    final normalized = code.trim().toLowerCase();
    return normalized.isEmpty ? null : normalized;
  }

  Future<http.Response> _send(http.Request request) async {
    final streamedResponse = await _httpClient.send(request);
    return http.Response.fromStream(streamedResponse);
  }

  static AuthSession parseSuccessResponse(
    Object? responseBody, {
    DateTime? now,
  }) {
    try {
      return AuthSessionParser.parse(responseBody, now: now);
    } on AuthSessionParseException {
      throw const LoginApiException(LoginFailureKind.unreadable);
    }
  }

  void close() {
    if (_ownsHttpClient) _httpClient.close();
  }
}
