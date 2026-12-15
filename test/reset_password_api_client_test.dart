import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/password_recovery/services/reset_password_api_client.dart';

const _loginResponse = <String, Object?>{
  'accessToken': 'discard-this-token',
  'expiresAtUtc': '2099-06-01T12:30:00Z',
  'userId': '45bd63bb-9811-4f27-bd48-86749548ad99',
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'role': 2,
};

void main() {
  test(
    'recovery requests post trimmed email and require a 202 message',
    () async {
      var status = 202;
      var body = '{"message":"Accepted"}';
      final transport = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, ResetPasswordApiClient.requestCodeEndpoint);
        expect(jsonDecode(request.body), {'email': 'test@example.com'});
        return http.Response(
          body,
          status,
          headers: {'content-type': 'text/plain'},
        );
      });
      addTearDown(transport.close);
      final client = ResetPasswordApiClient(httpClient: transport);

      await client.requestRecoveryCode(' test@example.com ');
      body = '{}';
      await expectLater(
        client.requestRecoveryCode('test@example.com'),
        throwsA(isA<ResetPasswordApiException>()),
      );
      status = 400;
      body = '{"message":"Rejected"}';
      await expectLater(
        client.requestRecoveryCode('test@example.com'),
        throwsA(isA<ResetPasswordApiException>()),
      );
    },
  );

  test(
    'verification sends leading zeros and accepts JSON text/plain',
    () async {
      late http.Request sent;
      final httpClient = MockClient((request) async {
        sent = request;
        return http.Response(
          '{"ticket":"opaque-reset-ticket",'
          '"ticketExpiresAtUtc":"2099-06-01T12:30:00-05:00"}',
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final client = ResetPasswordApiClient(httpClient: httpClient);
      addTearDown(httpClient.close);

      final ticket = await client.verifyRecoveryCode(
        email: ' user@example.com ',
        code: '000042',
      );

      expect(sent.method, 'POST');
      expect(sent.url, ResetPasswordApiClient.verifyEndpoint);
      expect(sent.headers['content-type'], 'application/json');
      expect(jsonDecode(sent.body), {
        'email': 'user@example.com',
        'code': '000042',
      });
      expect((jsonDecode(sent.body) as Map).keys, ['email', 'code']);
      expect(ticket.ticket, 'opaque-reset-ticket');
      expect(ticket.expiresAtUtc.isUtc, isTrue);
      expect(ticket.expiresAtUtc, DateTime.utc(2099, 6, 1, 17, 30));
    },
  );

  test('verification maps invalid and expired machine error codes', () async {
    var responseCode = 'INVALID_OTP';
    final httpClient = MockClient((_) async {
      return http.Response(jsonEncode({'code': responseCode}), 400);
    });
    final client = ResetPasswordApiClient(httpClient: httpClient);
    addTearDown(httpClient.close);

    for (final expected in [
      (code: 'INVALID_OTP', kind: ResetPasswordFailureKind.invalidCode),
      (code: 'OTP_EXPIRED', kind: ResetPasswordFailureKind.expiredCode),
    ]) {
      responseCode = expected.code;
      await expectLater(
        client.verifyRecoveryCode(email: 'user@example.com', code: '000042'),
        throwsA(
          isA<ResetPasswordApiException>().having(
            (error) => error.kind,
            'kind',
            expected.kind,
          ),
        ),
      );
    }
  });

  test('missing, malformed, and expired tickets are rejected', () async {
    var body =
        '{"ticket":"ticket","ticketExpiresAtUtc":"2099-01-01T00:00:00Z"}';
    final httpClient = MockClient((_) async => http.Response(body, 200));
    final client = ResetPasswordApiClient(
      httpClient: httpClient,
      clock: () => DateTime.utc(2026),
    );
    addTearDown(httpClient.close);

    await client.verifyRecoveryCode(email: 'user@example.com', code: '123456');
    body = '{"ticket":" ","ticketExpiresAtUtc":"2099-01-01T00:00:00Z"}';
    await expectLater(
      client.verifyRecoveryCode(email: 'user@example.com', code: '123456'),
      throwsA(isA<ResetPasswordApiException>()),
    );
    body = '{"ticket":"ticket","ticketExpiresAtUtc":"not-a-date"}';
    await expectLater(
      client.verifyRecoveryCode(email: 'user@example.com', code: '123456'),
      throwsA(isA<ResetPasswordApiException>()),
    );
    body = '{"ticket":"ticket","ticketExpiresAtUtc":"2025-01-01T00:00:00Z"}';
    await expectLater(
      client.verifyRecoveryCode(email: 'user@example.com', code: '123456'),
      throwsA(
        isA<ResetPasswordApiException>().having(
          (error) => error.kind,
          'kind',
          ResetPasswordFailureKind.expiredCode,
        ),
      ),
    );
  });

  test('reset sends exact ticket fields and discards LoginResponse', () async {
    late http.Request sent;
    final httpClient = MockClient((request) async {
      sent = request;
      return http.Response(
        jsonEncode(_loginResponse),
        200,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final client = ResetPasswordApiClient(httpClient: httpClient);
    addTearDown(httpClient.close);

    await client.resetPassword(
      email: 'recover@example.com',
      ticket: 'verified-ticket',
      newPassword: '  New pass!  ',
      confirmPassword: '  New pass!  ',
    );

    expect(sent.method, 'POST');
    expect(sent.url, ResetPasswordApiClient.endpoint);
    expect(sent.headers['content-type'], 'application/json');
    expect(jsonDecode(sent.body), {
      'email': 'recover@example.com',
      'ticket': 'verified-ticket',
      'newPassword': '  New pass!  ',
      'confirmPassword': '  New pass!  ',
    });
    expect((jsonDecode(sent.body) as Map).keys, [
      'email',
      'ticket',
      'newPassword',
      'confirmPassword',
    ]);
  });

  test(
    'expired and rejected reset tickets are classified from error code',
    () async {
      var code = 'RESET_TICKET_EXPIRED';
      final httpClient = MockClient(
        (_) async => http.Response(jsonEncode({'code': code}), 400),
      );
      final client = ResetPasswordApiClient(httpClient: httpClient);
      addTearDown(httpClient.close);
      for (final expected in [
        (
          code: 'RESET_TICKET_EXPIRED',
          kind: ResetPasswordFailureKind.expiredTicket,
        ),
        (
          code: 'INVALID_RESET_TICKET',
          kind: ResetPasswordFailureKind.rejectedTicket,
        ),
      ]) {
        code = expected.code;
        await expectLater(
          client.resetPassword(
            email: 'user@example.com',
            ticket: 'ticket',
            newPassword: 'new-pass',
            confirmPassword: 'new-pass',
          ),
          throwsA(
            isA<ResetPasswordApiException>().having(
              (error) => error.kind,
              'kind',
              expected.kind,
            ),
          ),
        );
      }
    },
  );

  test('timeout is reported without retrying the request', () async {
    var requestCount = 0;
    final httpClient = MockClient((_) {
      requestCount++;
      return Completer<http.Response>().future;
    });
    final client = ResetPasswordApiClient(
      httpClient: httpClient,
      timeout: const Duration(milliseconds: 5),
    );
    addTearDown(httpClient.close);

    await expectLater(
      client.verifyRecoveryCode(email: 'user@example.com', code: '123456'),
      throwsA(
        isA<ResetPasswordApiException>().having(
          (error) => error.kind,
          'kind',
          ResetPasswordFailureKind.timeout,
        ),
      ),
    );
    expect(requestCount, 1);
  });
}
