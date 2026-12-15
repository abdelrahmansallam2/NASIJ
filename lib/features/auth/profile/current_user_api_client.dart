import 'dart:async';

import 'package:http/http.dart' as http;

import '../session/auth_session.dart';
import 'current_user.dart';

enum CurrentUserFailureKind {
  unauthorized,
  timeout,
  network,
  server,
  unexpected,
  unreadable,
}

class CurrentUserApiException implements Exception {
  const CurrentUserApiException(this.kind);

  final CurrentUserFailureKind kind;
}

class CurrentUserApiClient {
  CurrentUserApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null;

  static final Uri endpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/me',
  );

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;

  Future<CurrentUser> getCurrentUser(AuthSession session) async {
    final request = http.Request('GET', endpoint)
      ..headers['Accept'] = 'application/json, text/plain'
      ..headers['Authorization'] = 'Bearer ${session.accessToken}';

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 401) {
        throw const CurrentUserApiException(
          CurrentUserFailureKind.unauthorized,
        );
      }
      if (response.statusCode == 200) {
        try {
          return CurrentUser.parse(response.body);
        } on CurrentUserParseException {
          throw const CurrentUserApiException(
            CurrentUserFailureKind.unreadable,
          );
        }
      }
      if (response.statusCode >= 500) {
        throw const CurrentUserApiException(CurrentUserFailureKind.server);
      }
      throw const CurrentUserApiException(CurrentUserFailureKind.unexpected);
    } on TimeoutException {
      throw const CurrentUserApiException(CurrentUserFailureKind.timeout);
    } on CurrentUserApiException {
      rethrow;
    } catch (_) {
      throw const CurrentUserApiException(CurrentUserFailureKind.network);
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
