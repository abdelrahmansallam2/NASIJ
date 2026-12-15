import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/profile/current_user.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/session/auth_session.dart';

const _validCurrentUser = <String, Object?>{
  'id': '45bd63bb-9811-4f27-bd48-86749548ad99',
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'accountStatus': 17,
  'role': 38,
  'createdAtUtc': '2024-03-01T12:30:00+03:00',
  'lastLoginAtUtc': '2024-04-02T01:02:03-04:00',
  'customerType': 94,
  'phoneNumber': null,
  'preferences': '{"newsletter":true}',
  'specialization': null,
  'bio': 'Profile text',
  'experienceYears': '12',
  'factoryName': null,
  'country': 'Egypt',
  'city': null,
  'address': 'Main street',
  'productionCapacityPerMonth': '-2147483648',
};

AuthSession _session() => AuthSession(
  accessToken: 'opaque-bearer-token',
  expiresAtUtc: DateTime.utc(2099, 1, 1),
  userId: _validCurrentUser['id']! as String,
  name: 'Sign-in name',
  email: 'sign-in@example.com',
  role: 2,
);

void main() {
  test(
    'GET sends only bearer auth and parses text/plain profile JSON',
    () async {
      late http.Request sent;
      final client = MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode(_validCurrentUser),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final api = CurrentUserApiClient(httpClient: client);
      addTearDown(client.close);

      final user = await api.getCurrentUser(_session());

      expect(sent.method, 'GET');
      expect(sent.url, CurrentUserApiClient.endpoint);
      expect(sent.url.query, isEmpty);
      expect(sent.headers['authorization'], 'Bearer opaque-bearer-token');
      expect(sent.body, isEmpty);
      expect(user.id, _validCurrentUser['id']);
      expect(user.name, 'Ada Lovelace');
      expect(user.email, 'ada@example.com');
      expect(user.accountStatus, 17);
      expect(user.role, 38);
      expect(user.customerType, 94);
      expect(user.createdAtUtc, DateTime.utc(2024, 3, 1, 9, 30));
      expect(user.lastLoginAtUtc, DateTime.utc(2024, 4, 2, 5, 2, 3));
      expect(user.createdAtUtc.isUtc, isTrue);
      expect(user.lastLoginAtUtc!.isUtc, isTrue);
      expect(user.experienceYears, 12);
      expect(user.productionCapacityPerMonth, -2147483648);
      expect(user.phoneNumber, isNull);
      expect(user.preferences, '{"newsletter":true}');
      expect(user.specialization, isNull);
    },
  );

  test(
    'phoneNumber null succeeds while an omitted key is unreadable',
    () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        final body = Map<String, Object?>.of(_validCurrentUser);
        if (calls > 1) body.remove('phoneNumber');
        return http.Response(
          jsonEncode(body),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final api = CurrentUserApiClient(httpClient: client);
      addTearDown(client.close);

      final user = await api.getCurrentUser(_session());
      expect(user.phoneNumber, isNull);

      await expectLater(
        api.getCurrentUser(_session()),
        throwsA(
          isA<CurrentUserApiException>().having(
            (error) => error.kind,
            'kind',
            CurrentUserFailureKind.unreadable,
          ),
        ),
      );
      expect(calls, 2);
    },
  );

  test('every CurrentUser contract key is required', () {
    const contractKeys = <String>[
      'id',
      'name',
      'email',
      'accountStatus',
      'role',
      'createdAtUtc',
      'lastLoginAtUtc',
      'customerType',
      'phoneNumber',
      'preferences',
      'specialization',
      'bio',
      'experienceYears',
      'factoryName',
      'country',
      'city',
      'address',
      'productionCapacityPerMonth',
    ];
    expect(_validCurrentUser.keys.toSet(), contractKeys.toSet());

    for (final key in contractKeys) {
      final withoutKey = Map<String, Object?>.of(_validCurrentUser)
        ..remove(key);
      expect(
        () => CurrentUser.parse(withoutKey),
        throwsA(isA<CurrentUserParseException>()),
        reason: 'expected an omitted $key to be rejected',
      );
    }
  });

  test('malformed contract values are rejected instead of coerced', () {
    final malformed = <String, Object?>{
      'id': 'not-a-uuid',
      'name': 7,
      'email': false,
      'role': 'Customer',
      'accountStatus': 'Pending',
      'createdAtUtc': null,
      'lastLoginAtUtc': 'not-a-date',
      'customerType': 'not-an-int',
      'phoneNumber': 42,
      'preferences': <String>[],
      'specialization': 1,
      'bio': false,
      'factoryName': 2,
      'country': 3,
      'city': 4,
      'address': 5,
    };
    for (final entry in malformed.entries) {
      final body = Map<String, Object?>.of(_validCurrentUser)
        ..[entry.key] = entry.value;
      expect(
        () => CurrentUser.parse(body),
        throwsA(isA<CurrentUserParseException>()),
        reason: 'expected ${entry.key} to be rejected',
      );
    }
  });

  test('timestamps must carry an explicit timezone', () {
    for (final field in ['createdAtUtc', 'lastLoginAtUtc']) {
      final body = Map<String, Object?>.of(_validCurrentUser)
        ..[field] = '2024-03-01T12:30:00';
      expect(
        () => CurrentUser.parse(body),
        throwsA(isA<CurrentUserParseException>()),
        reason: 'expected $field without a timezone to be rejected',
      );
    }
  });

  test('int32 fields accept int32 integers and contract strings', () {
    const cases = <Object?>[
      -2147483648,
      2147483647,
      '-2147483648',
      '2147483647',
      '0',
      '-0',
      null,
    ];
    for (final field in ['experienceYears', 'productionCapacityPerMonth']) {
      for (final value in cases) {
        final body = Map<String, Object?>.of(_validCurrentUser)
          ..[field] = value;
        final user = CurrentUser.parse(body);
        final parsed = field == 'experienceYears'
            ? user.experienceYears
            : user.productionCapacityPerMonth;
        final expected = value is String ? int.parse(value) : value;
        expect(parsed, expected, reason: '$field=$value');
      }
    }
  });

  test('int32 fields reject overflow and non-contract strings', () {
    const rejected = <Object?>[
      '01',
      '+1',
      ' 1',
      '1.0',
      '2147483648',
      '-2147483649',
      2147483648,
      -2147483649,
      1.5,
      true,
    ];
    for (final field in ['experienceYears', 'productionCapacityPerMonth']) {
      for (final value in rejected) {
        final body = Map<String, Object?>.of(_validCurrentUser)
          ..[field] = value;
        expect(
          () => CurrentUser.parse(body),
          throwsA(isA<CurrentUserParseException>()),
          reason: 'expected $field=$value to be rejected',
        );
      }
    }
  });

  test('unknown integer role, status and customer type are preserved', () {
    final body = Map<String, Object?>.of(_validCurrentUser)
      ..['role'] = 999
      ..['accountStatus'] = -1
      ..['customerType'] = 123456;
    final user = CurrentUser.parse(body);
    expect(user.role, 999);
    expect(user.accountStatus, -1);
    expect(user.customerType, 123456);
  });

  test('wrong-type nullable field is reported as unreadable', () async {
    final invalidProfile = Map<String, Object?>.of(_validCurrentUser)
      ..['bio'] = 99;
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode(invalidProfile),
        200,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final api = CurrentUserApiClient(httpClient: client);
    addTearDown(client.close);

    await expectLater(
      api.getCurrentUser(_session()),
      throwsA(
        isA<CurrentUserApiException>().having(
          (error) => error.kind,
          'kind',
          CurrentUserFailureKind.unreadable,
        ),
      ),
    );
  });

  test('401 status is recognized even for an unreadable error body', () async {
    final client = MockClient((_) async => http.Response('not json', 401));
    final api = CurrentUserApiClient(httpClient: client);
    addTearDown(client.close);

    await expectLater(
      api.getCurrentUser(_session()),
      throwsA(
        isA<CurrentUserApiException>().having(
          (error) => error.kind,
          'kind',
          CurrentUserFailureKind.unauthorized,
        ),
      ),
    );
  });

  test('invalid 200 profile is reported as unreadable', () async {
    final invalidProfile = Map<String, Object?>.of(_validCurrentUser)
      ..['id'] = 'not-a-uuid';
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode(invalidProfile),
        200,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final api = CurrentUserApiClient(httpClient: client);
    addTearDown(client.close);

    await expectLater(
      api.getCurrentUser(_session()),
      throwsA(
        isA<CurrentUserApiException>().having(
          (error) => error.kind,
          'kind',
          CurrentUserFailureKind.unreadable,
        ),
      ),
    );
  });
}
