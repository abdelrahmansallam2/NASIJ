import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../session/auth_session_parser.dart';
import '../models/choose_role_option.dart';
import '../models/registration_draft.dart';

/// The subset of a confirmed 201 registration response the app can rely on.
///
/// Verification only needs [email]; [id] is kept when the backend returns a
/// valid UUID because existing callers carry it forward. Fields that are
/// missing or malformed stay `null` rather than being invented.
class RegisteredAccount {
  const RegisteredAccount({
    required this.email,
    this.id,
    this.name,
    this.role,
    this.accountStatus,
  });

  final String? id;
  final String? name;
  final String email;
  final int? role;
  final int? accountStatus;
}

enum RegistrationFailureKind {
  conflict,
  validationError,
  unauthorized,
  server,
  network,
  request,
  timeout,
  unreadableResponse,
}

/// A single backend validation entry, for example `Specialization`.
class RegistrationFieldError {
  const RegistrationFieldError({required this.field, required this.messages});

  final String field;
  final List<String> messages;

  String get normalizedField => field.trim().toLowerCase();
}

class RegistrationApiException implements Exception {
  const RegistrationApiException(
    this.kind, {
    this.code,
    this.message,
    this.field,
    this.fieldErrors = const [],
    this.statusCode,
  });

  final RegistrationFailureKind kind;
  final String? code;

  /// The backend `errorMessage`, kept for diagnostics and conflict handling.
  /// It is never written to logs together with credentials.
  final String? message;

  /// First reported field, retained for callers that only need one.
  final String? field;
  final List<RegistrationFieldError> fieldErrors;
  final int? statusCode;

  bool get isDuplicateAccount => kind == RegistrationFailureKind.conflict;

  bool get isDuplicateEmail {
    if (!isDuplicateAccount) return false;
    final normalizedCode = (code ?? '').toLowerCase();
    return normalizedCode.contains('email') ||
        fieldErrors.any((error) => error.normalizedField == 'email');
  }

  bool get isDuplicatePhone {
    if (!isDuplicateAccount) return false;
    final normalizedCode = (code ?? '').toLowerCase();
    return normalizedCode.contains('phone') ||
        normalizedCode.contains('mobile') ||
        fieldErrors.any(
          (error) =>
              error.normalizedField == 'phonenumber' ||
              error.normalizedField == 'mobile',
        );
  }

  /// Safe to log: contains no password, token, OTP, or personal values.
  String get diagnosticSummary {
    final fields = fieldErrors
        .map((error) => error.normalizedField)
        .where((value) => value.isNotEmpty)
        .join(',');
    return 'RegistrationApiException(kind: ${kind.name}, '
        'status: ${statusCode ?? '-'}, code: ${code ?? '-'}, '
        'fields: [${fields.isEmpty ? '-' : fields}])';
  }
}

class RegistrationApiClient {
  RegistrationApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null;

  static final Uri endpoint = Uri.parse(
    'https://nasij.runasp.net/api/v1/auth/register',
  );

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;

  Future<RegisteredAccount> register(RegistrationDraft draft) async {
    final request = http.Request('POST', endpoint)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json, text/plain'
      ..body = jsonEncode(buildPayload(draft));

    try {
      final response = await _send(request).timeout(timeout);
      if (response.statusCode == 201) {
        // A confirmed 201 may omit or malform fields the verification step
        // does not use. The submitted, already-validated email is the safe
        // fallback if the response does not carry a usable one.
        return parseSuccessResponse(response.body, fallbackEmail: draft.email);
      }
      final kind = switch (response.statusCode) {
        400 => RegistrationFailureKind.validationError,
        401 => RegistrationFailureKind.unauthorized,
        409 => RegistrationFailureKind.conflict,
        >= 500 => RegistrationFailureKind.server,
        _ => RegistrationFailureKind.request,
      };
      throw _errorFromResponse(kind, response);
    } on TimeoutException {
      throw const RegistrationApiException(RegistrationFailureKind.timeout);
    } on RegistrationApiException {
      rethrow;
    } on http.ClientException {
      throw const RegistrationApiException(RegistrationFailureKind.network);
    } catch (_) {
      throw const RegistrationApiException(RegistrationFailureKind.request);
    }
  }

  Future<http.Response> _send(http.Request request) async {
    final streamedResponse = await _httpClient.send(request);
    return http.Response.fromStream(streamedResponse);
  }

  static Map<String, Object?> buildPayload(RegistrationDraft draft) {
    final firstName = draft.firstName.trim();
    final lastName = draft.lastName.trim();
    final name = [
      firstName,
      lastName,
    ].where((part) => part.isNotEmpty).join(' ');
    final callingCode = draft.callingCode.trim();
    final callingCodeDigits = callingCode.replaceAll(RegExp(r'\D'), '');
    final mobileDigits = draft.mobileNumber.replaceAll(RegExp(r'\D'), '');
    final phoneNumber = '+$callingCodeDigits$mobileDigits';
    final isDesigner = draft.role == ChooseRoleOption.designer;
    final isFactory = draft.role == ChooseRoleOption.factoryTailor;

    return <String, Object?>{
      'name': name,
      'email': draft.email.trim(),
      'phoneNumber': phoneNumber,
      'password': draft.password,
      'confirmPassword': draft.confirmPassword,
      'role': switch (draft.role) {
        ChooseRoleOption.customer => 1,
        ChooseRoleOption.designer => 2,
        ChooseRoleOption.factoryTailor => 3,
      },
      'customerType': switch (draft.role) {
        ChooseRoleOption.customer => switch (draft.customerType) {
          CustomerType.individual => 0,
          CustomerType.business => 1,
          null => null,
        },
        ChooseRoleOption.designer || ChooseRoleOption.factoryTailor => null,
      },
      'preferences': null,
      'specialization': isDesigner ? _optionalText(draft.specialization) : null,
      'bio': isDesigner ? _optionalText(draft.bio) : null,
      'experienceYears': isDesigner
          ? _optionalInt(draft.experienceYears)
          : null,
      'factoryName': isFactory ? _optionalText(draft.factoryName) : null,
      'country': isFactory ? _optionalText(draft.country) : null,
      'city': isFactory ? _optionalText(draft.city) : null,
      'address': isFactory ? _optionalText(draft.address) : null,
      'productionCapacityPerMonth': isFactory
          ? _optionalInt(draft.productionCapacityPerMonth)
          : null,
    };
  }

  static String? _optionalText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static int? _optionalInt(String value) {
    final text = value.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  static RegisteredAccount parseSuccessResponse(
    Object? responseBody, {
    String? fallbackEmail,
  }) {
    final fallback = _usableEmail(fallbackEmail);
    final decoded = AuthSessionParser.decodeJsonObject(responseBody);
    if (decoded is! Map) {
      if (fallback != null) return RegisteredAccount(email: fallback);
      throw const RegistrationApiException(
        RegistrationFailureKind.unreadableResponse,
      );
    }

    final email = _usableEmail(decoded['email']) ?? fallback;
    if (email == null) {
      throw const RegistrationApiException(
        RegistrationFailureKind.unreadableResponse,
      );
    }

    final rawId = decoded['id'];
    final id = rawId is String && _uuidPattern.hasMatch(rawId) ? rawId : null;
    final rawName = decoded['name'];
    final name = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : null;
    final rawAccountStatus = decoded['accountStatus'];
    final accountStatus = rawAccountStatus is int ? rawAccountStatus : null;

    return RegisteredAccount(
      id: id,
      name: name,
      email: email,
      // Reuse the shared numeric/string mapping, but never guess a role.
      role: AuthSessionParser.tryParseRole(decoded['role']),
      accountStatus: accountStatus,
    );
  }

  static String? _usableEmail(Object? value) {
    if (value is! String) return null;
    final email = value.trim();
    return email.isEmpty ? null : email;
  }

  static RegistrationApiException _errorFromResponse(
    RegistrationFailureKind kind,
    http.Response response,
  ) {
    final decoded = AuthSessionParser.decodeJsonObject(response.body);
    String? code;
    String? message;
    var statusCode = response.statusCode;
    final fieldErrors = <RegistrationFieldError>[];

    if (decoded is Map) {
      final rawCode = decoded['code'];
      if (rawCode is String && rawCode.trim().isNotEmpty) {
        code = rawCode.trim();
      }
      final rawMessage = decoded['errorMessage'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage.trim();
      }
      final rawStatus = decoded['statusCode'];
      if (rawStatus is int) statusCode = rawStatus;

      final rawErrors = decoded['errors'];
      if (rawErrors is List) {
        for (final item in rawErrors) {
          if (item is! Map) continue;
          final rawField = item['field'];
          final rawMessages = item['errors'];
          if (rawField is! String || rawField.trim().isEmpty) continue;
          if (rawMessages is! List) continue;
          final messages = rawMessages
              .whereType<String>()
              .map((value) => value.trim())
              .where((value) => value.isNotEmpty)
              .toList(growable: false);
          if (messages.isEmpty) continue;
          fieldErrors.add(
            RegistrationFieldError(field: rawField.trim(), messages: messages),
          );
        }
      }
    }

    return RegistrationApiException(
      kind,
      code: code,
      message: message,
      field: fieldErrors.isEmpty ? null : fieldErrors.first.field,
      fieldErrors: List.unmodifiable(fieldErrors),
      statusCode: statusCode,
    );
  }

  void close() {
    if (_ownsHttpClient) _httpClient.close();
  }
}
