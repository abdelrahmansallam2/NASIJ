import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';

const _sessionJson = <String, Object?>{
  'accessToken': 'opaque-token-value',
  'expiresAtUtc': '2099-06-01T12:30:00+03:00',
  'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'role': 3,
};

void main() {
  test(
    'login sends the exact two-field request and parses JSON text',
    () async {
      http.Request? sentRequest;
      final transport = MockClient((request) async {
        sentRequest = request;
        return http.Response(
          jsonEncode(_sessionJson),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = LoginApiClient(httpClient: transport);
      addTearDown(transport.close);

      final session = await client.login('  ada@example.com ', '  Pa ss  ');

      expect(sentRequest!.method, 'POST');
      expect(sentRequest!.url, LoginApiClient.endpoint);
      expect(
        sentRequest!.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/login',
      );
      expect(sentRequest!.headers['content-type'], 'application/json');
      expect(sentRequest!.headers['accept'], 'application/json, text/plain');
      expect(jsonDecode(sentRequest!.body), {
        'email': 'ada@example.com',
        'password': '  Pa ss  ',
      });
      expect((jsonDecode(sentRequest!.body) as Map).keys, [
        'email',
        'password',
      ]);
      expect(session.accessToken, 'opaque-token-value');
      expect(session.expiresAtUtc, DateTime.utc(2099, 6, 1, 9, 30));
      expect(session.userId, _sessionJson['userId']);
      expect(session.name, 'Ada Lovelace');
      expect(session.email, 'ada@example.com');
      expect(session.role, 3);
    },
  );

  test('login parser accepts an already decoded JSON object', () {
    final session = LoginApiClient.parseSuccessResponse(_sessionJson);
    expect(session.role, 3);
    expect(session.expiresAtUtc.isUtc, isTrue);
  });

  test('malformed, incomplete, and expired 200 responses are rejected', () {
    final expired = {..._sessionJson, 'expiresAtUtc': '2000-01-01T00:00:00Z'};
    final missingToken = {..._sessionJson}..remove('accessToken');
    final invalidExpiry = {..._sessionJson, 'expiresAtUtc': 'tomorrow-ish'};
    for (final response in [
      '',
      'not json',
      '{}',
      expired,
      missingToken,
      invalidExpiry,
    ]) {
      expect(
        () => LoginApiClient.parseSuccessResponse(response),
        throwsA(
          isA<LoginApiException>().having(
            (error) => error.kind,
            'kind',
            LoginFailureKind.unreadable,
          ),
        ),
      );
    }
  });

  test(
    '401 maps to unauthorized without parsing or exposing its body',
    () async {
      final transport = MockClient((_) async {
        return http.Response(
          '{"code":"undocumented","errorMessage":"private","statusCode":401}',
          401,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = LoginApiClient(httpClient: transport);
      addTearDown(transport.close);

      await expectLater(
        client.login('ada@example.com', 'secret'),
        throwsA(
          isA<LoginApiException>().having(
            (error) => error.kind,
            'kind',
            LoginFailureKind.unauthorized,
          ),
        ),
      );
    },
  );

  test(
    '403 email_not_verified maps to a dedicated failure, not unauthorized',
    () async {
      final transport = MockClient((_) async {
        return http.Response(
          '{"code":"email_not_verified","errorMessage":'
          '"Your email address isn\'t verified yet. Check your inbox.",'
          '"statusCode":403}',
          403,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = LoginApiClient(httpClient: transport);
      addTearDown(transport.close);

      await expectLater(
        client.login('awaiting@example.com', 'Secret123!'),
        throwsA(
          isA<LoginApiException>()
              .having(
                (error) => error.kind,
                'kind',
                LoginFailureKind.unverifiedEmail,
              )
              .having((error) => error.code, 'code', 'email_not_verified')
              .having(
                (error) => error.isEmailNotVerified,
                'isUnverified',
                true,
              ),
        ),
      );
    },
  );

  test(
    'other 403 responses stay generic and never become unauthorized',
    () async {
      final transport = MockClient((_) async {
        return http.Response(
          '{"code":"forbidden","errorMessage":"private","statusCode":403}',
          403,
        );
      });
      final client = LoginApiClient(httpClient: transport);
      addTearDown(transport.close);

      await expectLater(
        client.login('ada@example.com', 'Secret123!'),
        throwsA(
          isA<LoginApiException>()
              .having(
                (error) => error.kind,
                'kind',
                LoginFailureKind.unexpected,
              )
              .having(
                (error) => error.isEmailNotVerified,
                'isUnverified',
                false,
              ),
        ),
      );
    },
  );

  test('network errors and timeouts are classified without retry', () async {
    final stalled = Completer<http.Response>();
    var requestCount = 0;
    final transport = MockClient((_) {
      requestCount++;
      return stalled.future;
    });
    final client = LoginApiClient(
      httpClient: transport,
      timeout: const Duration(milliseconds: 10),
    );
    addTearDown(transport.close);

    await expectLater(
      client.login('ada@example.com', 'secret'),
      throwsA(
        isA<LoginApiException>().having(
          (error) => error.kind,
          'kind',
          LoginFailureKind.timeout,
        ),
      ),
    );
    expect(requestCount, 1);

    final failingTransport = MockClient((_) async {
      throw http.ClientException('offline');
    });
    final failingClient = LoginApiClient(httpClient: failingTransport);
    addTearDown(failingTransport.close);
    await expectLater(
      failingClient.login('ada@example.com', 'secret'),
      throwsA(
        isA<LoginApiException>().having(
          (error) => error.kind,
          'kind',
          LoginFailureKind.network,
        ),
      ),
    );
  });

  test('session store clears a session when its expiry passes', () {
    var now = DateTime.utc(2026, 1, 1);
    final store = AuthSessionStore(clock: () => now);
    final session = AuthSession(
      accessToken: 'opaque',
      expiresAtUtc: DateTime.utc(2026, 1, 2),
      userId: '45bd63bb-9811-4f27-bd48-86749548ad01',
      name: 'Ada',
      email: 'ada@example.com',
      role: 2,
    );
    store.establish(session);
    expect(store.currentSession, same(session));
    now = DateTime.utc(2026, 1, 3);
    expect(store.currentSession, isNull);
  });
}
