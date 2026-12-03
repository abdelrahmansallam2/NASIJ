import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/registration/services/verify_email_api_client.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/session/auth_session_parser.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';

const String _accessToken = 'opaque-token-value';
const String _userId = '45bd63bb-9811-4f27-bd48-86749548ad01';

Map<String, Object?> _sessionBody({Object? role = 1}) => {
  'accessToken': _accessToken,
  'expiresAtUtc': '2099-06-01T12:30:00+03:00',
  'userId': _userId,
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'role': role,
};

Map<String, Object?> _currentUserBody({Object? role = 1}) => {
  'id': _userId,
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'accountStatus': 0,
  'role': role,
  'createdAtUtc': '2024-03-01T12:30:00+03:00',
  'lastLoginAtUtc': null,
  'customerType': null,
  'phoneNumber': null,
  'preferences': null,
  'specialization': null,
  'bio': null,
  'experienceYears': null,
  'factoryName': null,
  'country': null,
  'city': null,
  'address': null,
  'productionCapacityPerMonth': null,
};

void main() {
  test('numeric roles keep their documented integer values', () {
    for (final role in [0, 1, 2, 3, 7]) {
      expect(AuthSessionParser.parse(_sessionBody(role: role)).role, role);
    }
  });

  test('exact backend role names map to their numeric values', () {
    const mappings = <String, int>{
      'Admin': 0,
      'Customer': 1,
      'Designer': 2,
      'Factory': 3,
    };
    for (final entry in mappings.entries) {
      final session = AuthSessionParser.parse(_sessionBody(role: entry.key));
      expect(session.role, entry.value, reason: entry.key);
    }
  });

  test('unknown and wrongly-cased role strings are rejected clearly', () {
    for (final role in ['Administrator', 'customer', 'FACTORY', '']) {
      expect(
        () => AuthSessionParser.parse(_sessionBody(role: role)),
        throwsA(
          isA<AuthSessionParseException>().having(
            (error) => error.message,
            'message',
            contains('Unsupported role string'),
          ),
        ),
        reason: role,
      );
    }
  });

  test('missing and non-text role values are rejected', () {
    for (final role in [null, true, 1.0, <String>[]]) {
      expect(
        () => AuthSessionParser.parse(_sessionBody(role: role)),
        throwsA(
          isA<AuthSessionParseException>().having(
            (error) => error.message,
            'message',
            'Missing or invalid role value.',
          ),
        ),
        reason: '$role',
      );
    }
  });

  test('string roles do not weaken the other session validations', () {
    final invalidBodies = <Map<String, Object?>>[
      _sessionBody(role: 'Customer')..remove('accessToken'),
      _sessionBody(role: 'Customer')..['accessToken'] = '   ',
      _sessionBody(role: 'Customer')..['userId'] = 'not-a-uuid',
      _sessionBody(role: 'Customer')..['name'] = '   ',
      _sessionBody(role: 'Customer')..['email'] = '',
      _sessionBody(role: 'Customer')..['expiresAtUtc'] = 'tomorrow-ish',
      _sessionBody(role: 'Customer')..['expiresAtUtc'] = '2000-01-01T00:00:00Z',
    ];

    for (final body in invalidBodies) {
      expect(
        () => AuthSessionParser.parse(body),
        throwsA(isA<AuthSessionParseException>()),
        reason: '$body',
      );
    }
  });

  test('login parsing uses the same role compatibility', () {
    expect(
      LoginApiClient.parseSuccessResponse(_sessionBody(role: 'Customer')).role,
      1,
    );
    expect(LoginApiClient.parseSuccessResponse(_sessionBody(role: 3)).role, 3);
  });

  test('/me rejects a named role while Login keeps accepting it', () async {
    expect(
      LoginApiClient.parseSuccessResponse(_sessionBody(role: 'Customer')).role,
      1,
    );

    final client = MockClient(
      (_) async => http.Response(
        jsonEncode(_currentUserBody(role: 'Customer')),
        200,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    addTearDown(client.close);
    final api = CurrentUserApiClient(httpClient: client);

    await expectLater(
      api.getCurrentUser(
        AuthSession(
          accessToken: _accessToken,
          expiresAtUtc: DateTime.utc(2099),
          userId: _userId,
          name: 'Ada Lovelace',
          email: 'ada@example.com',
          role: 1,
        ),
      ),
      throwsA(
        isA<CurrentUserApiException>().having(
          (error) => error.kind,
          'kind',
          CurrentUserFailureKind.unreadable,
        ),
      ),
    );
  });

  test(
    'Verify Email with a string role establishes the session, then /me loads',
    () async {
      final requests = <http.Request>[];
      final transport = MockClient((request) async {
        requests.add(request);
        switch (request.url.path) {
          case '/api/v1/auth/verify-email':
            return http.Response(
              jsonEncode(_sessionBody(role: 'Customer')),
              200,
              headers: const {'content-type': 'text/plain'},
            );
          case '/api/v1/auth/me':
            return http.Response(
              jsonEncode(_currentUserBody(role: 1)),
              200,
              headers: const {'content-type': 'application/json'},
            );
          default:
            return http.Response('not found', 404);
        }
      });
      addTearDown(transport.close);

      final now = DateTime.utc(2026, 1, 1);
      final sessions = AuthSessionStore(clock: () => now);
      addTearDown(sessions.dispose);
      final verifyClient = VerifyEmailApiClient(
        httpClient: transport,
        clock: () => now,
      );
      final currentUserClient = CurrentUserApiClient(httpClient: transport);

      final session = await verifyClient.verify(
        email: 'ada@example.com',
        code: '123456',
      );

      expect(session.role, 1);
      expect(session.accessToken, _accessToken);
      expect(session.userId, _userId);
      expect(jsonDecode(requests.first.body), {
        'email': 'ada@example.com',
        'code': '123456',
      });

      sessions.establish(session);
      expect(sessions.currentSession, same(session));

      final currentUser = await currentUserClient.getCurrentUser(
        sessions.currentSession!,
      );

      expect(currentUser.role, 1);
      expect(currentUser.id, _userId);
      expect(requests.last.url.path, '/api/v1/auth/me');
      expect(requests.last.headers['Authorization'], 'Bearer $_accessToken');
    },
  );
}
