import 'dart:convert';

import 'auth_session.dart';

class AuthSessionParseException implements Exception {
  const AuthSessionParseException([this.message]);

  final String? message;

  @override
  String toString() {
    final detail = message;
    return detail == null
        ? 'AuthSessionParseException'
        : 'AuthSessionParseException: $detail';
  }
}

class AuthSessionParser {
  AuthSessionParser._();

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _dateTimeZonePattern = RegExp(
    r'(?:[zZ]|[+-]\d{2}:\d{2})$',
  );

  /// The live backend names roles instead of sending the documented integer.
  /// These are the exact, case-sensitive names it has been observed to send.
  static const Map<String, int> _roleByName = {
    'Admin': 0,
    'Customer': 1,
    'Designer': 2,
    'Factory': 3,
  };

  static AuthSession parse(Object? responseBody, {DateTime? now}) {
    final decoded = decodeJsonObject(responseBody);
    if (decoded is! Map) throw const AuthSessionParseException();

    final accessToken = decoded['accessToken'];
    final expiresAtUtcText = decoded['expiresAtUtc'];
    final userId = decoded['userId'];
    final name = decoded['name'];
    final email = decoded['email'];
    final roleValue = decoded['role'];
    final expiresAtUtc =
        expiresAtUtcText is String &&
            _dateTimeZonePattern.hasMatch(expiresAtUtcText)
        ? DateTime.tryParse(expiresAtUtcText)?.toUtc()
        : null;

    if (accessToken is! String || accessToken.trim().isEmpty) {
      throw const AuthSessionParseException();
    }
    if (expiresAtUtc == null) throw const AuthSessionParseException();
    if (userId is! String || !_uuidPattern.hasMatch(userId)) {
      throw const AuthSessionParseException();
    }
    if (name is! String || name.trim().isEmpty) {
      throw const AuthSessionParseException();
    }
    if (email is! String || email.trim().isEmpty) {
      throw const AuthSessionParseException();
    }
    final role = _parseRole(roleValue);
    if (!expiresAtUtc.isAfter((now ?? DateTime.now()).toUtc())) {
      throw const AuthSessionParseException();
    }

    return AuthSession(
      accessToken: accessToken,
      expiresAtUtc: expiresAtUtc,
      userId: userId,
      name: name,
      email: email,
      role: role,
    );
  }

  /// Returns the documented numeric role for a known API value, or `null`
  /// when the value is not a role this app understands. Callers that require
  /// a role should treat `null` as a parse failure rather than guessing.
  static int? tryParseRole(Object? value) {
    if (value is int) return value;
    if (value is String) return _roleByName[value];
    return null;
  }

  static int _parseRole(Object? value) {
    final role = tryParseRole(value);
    if (role != null) return role;
    if (value is String) {
      throw AuthSessionParseException(
        'Unsupported role string "${value.trim()}".',
      );
    }
    throw const AuthSessionParseException('Missing or invalid role value.');
  }

  static Object? decodeJsonObject(Object? body) {
    if (body is! String) return body;
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}
