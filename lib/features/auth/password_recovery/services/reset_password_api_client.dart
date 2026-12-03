import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../session/auth_session_parser.dart';

enum ResetPasswordFailureKind {
  badRequest,
  invalidCode,
  expiredCode,
  expiredTicket,
  rejectedTicket,
  timeout,
  network,
  unexpected,
  unreadable,
}

class ResetPasswordApiException implements Exception {
  const ResetPasswordApiException(this.kind, {this.errorCode});

  final ResetPasswordFailureKind kind;
  final String? errorCode;
}

class RecoveryResetTicket {
  const RecoveryResetTicket({required this.ticket, required this.expiresAtUtc});

  final String ticket;
  final DateTime expiresAtUtc;
}

class ResetPasswordApiClient {
  ResetPasswordApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    DateTime Function()? clock,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       _clock = clock ?? DateTime.now;

  static final Uri endpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/reset-password',
  );
  static final Uri verifyEndpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/verify-reset-otp',
  );
  static final Uri requestCodeEndpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/forgot-password',
  );

  static final RegExp _dateTimeZonePattern = RegExp(
    r'(?:[zZ]|[+-]\d{2}:\d{2})$',
  );

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;
  final DateTime Function() _clock;

  bool isTicketExpired(RecoveryResetTicket ticket) =>
      !ticket.expiresAtUtc.isAfter(_clock().toUtc());

  Future<void> requestRecoveryCode(String email) async {
    final request = http.Request('POST', requestCodeEndpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode({'email': email.trim()});
    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode != 202) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unexpected,
        );
      }
      final decoded = AuthSessionParser.decodeJsonObject(response.body);
      final message = decoded is Map ? decoded['message'] : null;
      if (message is! String || message.trim().isEmpty) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unreadable,
        );
      }
    } on TimeoutException {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.timeout);
    } on ResetPasswordApiException {
      rethrow;
    } catch (_) {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.network);
    }
  }

  Future<RecoveryResetTicket> verifyRecoveryCode({
    required String email,
    required String code,
  }) async {
    final request = http.Request('POST', verifyEndpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode({'email': email.trim(), 'code': code});

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 400) {
        final errorCode = _readErrorCode(response.body);
        throw ResetPasswordApiException(
          _failureKindForErrorCode(errorCode) ??
              ResetPasswordFailureKind.badRequest,
          errorCode: errorCode,
        );
      }
      if (response.statusCode != 200) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unexpected,
        );
      }

      final decoded = AuthSessionParser.decodeJsonObject(response.body);
      if (decoded is! Map) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unreadable,
        );
      }
      final ticket = decoded['ticket'];
      final expiresAtText = decoded['ticketExpiresAtUtc'];
      final expiresAtUtc =
          expiresAtText is String &&
              _dateTimeZonePattern.hasMatch(expiresAtText)
          ? DateTime.tryParse(expiresAtText)?.toUtc()
          : null;
      if (ticket is! String || ticket.trim().isEmpty || expiresAtUtc == null) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unreadable,
        );
      }
      if (!expiresAtUtc.isAfter(_clock().toUtc())) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.expiredCode,
        );
      }
      return RecoveryResetTicket(ticket: ticket, expiresAtUtc: expiresAtUtc);
    } on TimeoutException {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.timeout);
    } on ResetPasswordApiException {
      rethrow;
    } catch (_) {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.network);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String ticket,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final request = http.Request('POST', endpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode({
        'email': email,
        'ticket': ticket,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      });

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 400) {
        final errorCode = _readErrorCode(response.body);
        throw ResetPasswordApiException(
          _failureKindForErrorCode(errorCode) ??
              ResetPasswordFailureKind.badRequest,
          errorCode: errorCode,
        );
      }
      if (response.statusCode != 200) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unexpected,
        );
      }
      // LoginResponse is deliberately decoded and discarded. Password
      // recovery never establishes an authenticated session.
      if (AuthSessionParser.decodeJsonObject(response.body) is! Map) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unreadable,
        );
      }
    } on TimeoutException {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.timeout);
    } on ResetPasswordApiException {
      rethrow;
    } catch (_) {
      throw const ResetPasswordApiException(ResetPasswordFailureKind.network);
    }
  }

  String? _readErrorCode(String body) {
    final decoded = AuthSessionParser.decodeJsonObject(body);
    if (decoded is! Map) return null;
    final code = decoded['code'] ?? decoded['errorCode'];
    if (code is! String || code.trim().isEmpty) return null;
    return code.trim();
  }

  ResetPasswordFailureKind? _failureKindForErrorCode(String? errorCode) {
    if (errorCode == null) return null;
    final code = errorCode.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (code.contains('TICKET') &&
        (code.contains('EXPIRED') || code.contains('EXPIR'))) {
      return ResetPasswordFailureKind.expiredTicket;
    }
    if (code.contains('TICKET') &&
        (code.contains('INVALID') || code.contains('REJECT'))) {
      return ResetPasswordFailureKind.rejectedTicket;
    }
    if ((code.contains('OTP') || code.contains('CODE')) &&
        (code.contains('EXPIRED') || code.contains('EXPIR'))) {
      return ResetPasswordFailureKind.expiredCode;
    }
    if ((code.contains('OTP') || code.contains('CODE')) &&
        (code.contains('INVALID') || code.contains('INCORRECT'))) {
      return ResetPasswordFailureKind.invalidCode;
    }
    return null;
  }

  Future<http.Response> _send(http.Request request) async {
    final streamedResponse = await _httpClient.send(request);
    return http.Response.fromStream(streamedResponse);
  }

  void close() {
    if (_ownsHttpClient) _httpClient.close();
  }
}
