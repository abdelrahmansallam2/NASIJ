import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../session/auth_session.dart';
import '../../session/auth_session_parser.dart';

enum VerifyEmailFailureKind {
  badRequest,
  timeout,
  network,
  unexpected,
  unreadable,
}

class VerifyEmailApiException implements Exception {
  const VerifyEmailApiException(this.kind);

  final VerifyEmailFailureKind kind;
}

class VerifyEmailApiClient {
  VerifyEmailApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    DateTime Function()? clock,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       _clock = clock ?? DateTime.now;

  static final Uri endpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/verify-email',
  );

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;
  final DateTime Function() _clock;

  Future<AuthSession> verify({
    required String email,
    required String code,
  }) async {
    final request = http.Request('POST', endpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode({'email': email, 'code': code});

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 200) {
        try {
          return AuthSessionParser.parse(response.body, now: _clock());
        } on AuthSessionParseException {
          throw const VerifyEmailApiException(
            VerifyEmailFailureKind.unreadable,
          );
        }
      }
      if (response.statusCode == 400) {
        // No error-code meanings are documented, so callers use neutral copy.
        throw const VerifyEmailApiException(VerifyEmailFailureKind.badRequest);
      }
      throw const VerifyEmailApiException(VerifyEmailFailureKind.unexpected);
    } on TimeoutException {
      throw const VerifyEmailApiException(VerifyEmailFailureKind.timeout);
    } on VerifyEmailApiException {
      rethrow;
    } catch (_) {
      throw const VerifyEmailApiException(VerifyEmailFailureKind.network);
    }
  }

  Future<String> resend({required String email}) async {
    final request =
        http.Request(
            'POST',
            endpoint.replace(path: '/api/v1/auth/resend-verification'),
          )
          ..headers['Content-Type'] = 'application/json'
          ..headers['Accept'] = 'application/json, text/plain'
          ..body = jsonEncode({'email': email});

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode != 202) {
        throw const VerifyEmailApiException(VerifyEmailFailureKind.unexpected);
      }
      final decoded = AuthSessionParser.decodeJsonObject(response.body);
      if (decoded is! Map ||
          decoded['message'] is! String ||
          (decoded['message'] as String).trim().isEmpty) {
        throw const VerifyEmailApiException(VerifyEmailFailureKind.unreadable);
      }
      return decoded['message'] as String;
    } on TimeoutException {
      throw const VerifyEmailApiException(VerifyEmailFailureKind.timeout);
    } on VerifyEmailApiException {
      rethrow;
    } catch (_) {
      throw const VerifyEmailApiException(VerifyEmailFailureKind.network);
    }
  }

  Future<http.Response> _send(http.Request request) async {
    final streamedResponse = await _httpClient.send(request);
    return http.Response.fromStream(streamedResponse);
  }

  void close() {
    if (_ownsHttpClient) _httpClient.close();
  }
}
