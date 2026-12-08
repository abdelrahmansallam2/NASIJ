import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/registration/services/verify_email_api_client.dart';

void main() {
  test(
    'resend sends only the registration email and decodes text JSON',
    () async {
      http.Request? sentRequest;
      final transport = MockClient((request) async {
        sentRequest = request;
        return http.Response(
          jsonEncode({'message': 'accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = VerifyEmailApiClient(httpClient: transport);
      addTearDown(transport.close);

      expect(
        await client.resend(email: 'server-returned@example.com'),
        'accepted',
      );
      expect(sentRequest!.method, 'POST');
      expect(
        sentRequest!.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/resend-verification',
      );
      expect(sentRequest!.headers['content-type'], 'application/json');
      expect(jsonDecode(sentRequest!.body), {
        'email': 'server-returned@example.com',
      });
      expect((jsonDecode(sentRequest!.body) as Map).keys, ['email']);
    },
  );

  test('resend rejects malformed 202 bodies', () async {
    for (final body in ['', 'not json', '{}', '{"message":""}']) {
      final transport = MockClient((_) async {
        return http.Response(
          body,
          202,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = VerifyEmailApiClient(httpClient: transport);
      addTearDown(transport.close);

      await expectLater(
        client.resend(email: 'server-returned@example.com'),
        throwsA(
          isA<VerifyEmailApiException>().having(
            (error) => error.kind,
            'kind',
            VerifyEmailFailureKind.unreadable,
          ),
        ),
      );
    }
  });

  test('Verify Email timeout is classified and never retried', () async {
    final pending = Completer<http.Response>();
    var requestCount = 0;
    final transport = MockClient((_) {
      requestCount++;
      return pending.future;
    });
    final client = VerifyEmailApiClient(
      httpClient: transport,
      timeout: const Duration(milliseconds: 10),
    );
    addTearDown(transport.close);

    await expectLater(
      client.verify(email: 'user@example.com', code: '000042'),
      throwsA(
        isA<VerifyEmailApiException>().having(
          (error) => error.kind,
          'kind',
          VerifyEmailFailureKind.timeout,
        ),
      ),
    );
    expect(requestCount, 1);
  });

  test('resend timeout is classified and never retried', () async {
    final pending = Completer<http.Response>();
    var requestCount = 0;
    final transport = MockClient((_) {
      requestCount++;
      return pending.future;
    });
    final client = VerifyEmailApiClient(
      httpClient: transport,
      timeout: const Duration(milliseconds: 10),
    );
    addTearDown(transport.close);

    await expectLater(
      client.resend(email: 'server-returned@example.com'),
      throwsA(
        isA<VerifyEmailApiException>().having(
          (error) => error.kind,
          'kind',
          VerifyEmailFailureKind.timeout,
        ),
      ),
    );
    expect(requestCount, 1);
  });

  test('unexpected Verify Email statuses are classified', () async {
    final transport = MockClient(
      (_) async => http.Response('unavailable', 503),
    );
    final client = VerifyEmailApiClient(httpClient: transport);
    addTearDown(transport.close);

    await expectLater(
      client.verify(email: 'user@example.com', code: '000042'),
      throwsA(
        isA<VerifyEmailApiException>().having(
          (error) => error.kind,
          'kind',
          VerifyEmailFailureKind.unexpected,
        ),
      ),
    );
  });
}
