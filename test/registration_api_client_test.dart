import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/services/registration_api_client.dart';

const _account = <String, Object?>{
  'id': '45bd63bb-9811-4f27-bd48-86749548ad01',
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'role': 2,
  'accountStatus': 0,
};

void main() {
  test(
    'payload uses the register contract and preserves entered passwords',
    () {
      final payload = RegistrationApiClient.buildPayload(
        const RegistrationDraft(
          role: ChooseRoleOption.designer,
          firstName: '  Ada ',
          lastName: ' Lovelace  ',
          email: ' ada@example.com ',
          callingCode: '+20',
          mobileNumber: '1012345678',
          password: ' pass word ',
          confirmPassword: ' pass word ',
        ),
      );

      expect(payload.keys.toList(), [
        'name',
        'email',
        'phoneNumber',
        'password',
        'confirmPassword',
        'role',
        'customerType',
        'preferences',
        'specialization',
        'bio',
        'experienceYears',
        'factoryName',
        'country',
        'city',
        'address',
        'productionCapacityPerMonth',
      ]);
      expect(payload, {
        'name': 'Ada Lovelace',
        'email': 'ada@example.com',
        'phoneNumber': '+201012345678',
        'password': ' pass word ',
        'confirmPassword': ' pass word ',
        'role': 2,
        'customerType': null,
        'preferences': null,
        'specialization': null,
        'bio': null,
        'experienceYears': null,
        'factoryName': null,
        'country': null,
        'city': null,
        'address': null,
        'productionCapacityPerMonth': null,
      });
    },
  );

  test('mobile role values are mapped explicitly', () {
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(role: ChooseRoleOption.customer),
      )['role'],
      1,
    );
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(role: ChooseRoleOption.designer),
      )['role'],
      2,
    );
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(role: ChooseRoleOption.factoryTailor),
      )['role'],
      3,
    );
  });

  test('customer subtype values are explicit and nullable by role', () {
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(
          role: ChooseRoleOption.customer,
          customerType: CustomerType.individual,
        ),
      )['customerType'],
      0,
    );
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(
          role: ChooseRoleOption.customer,
          customerType: CustomerType.business,
        ),
      )['customerType'],
      1,
    );
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(role: ChooseRoleOption.customer),
      )['customerType'],
      isNull,
    );

    const selectedCustomer = RegistrationDraft(
      role: ChooseRoleOption.customer,
      customerType: CustomerType.business,
    );
    final changedRole = selectedCustomer.copyWith(
      role: ChooseRoleOption.designer,
    );
    expect(changedRole.customerType, isNull);
    expect(
      RegistrationApiClient.buildPayload(changedRole)['customerType'],
      isNull,
    );
    expect(
      RegistrationApiClient.buildPayload(
        const RegistrationDraft(
          role: ChooseRoleOption.factoryTailor,
          customerType: CustomerType.business,
        ),
      )['customerType'],
      isNull,
    );
    expect(selectedCustomer.copyWith().customerType, CustomerType.business);
  });

  test('400 validation_error reads the reported CustomerType field', () async {
    final httpClient = MockClient((_) async {
      return http.Response(
        '{"code":"validation_error","errors":[{"field":"CustomerType",'
        '"errors":["\'Customer Type\' must not be empty."]}],'
        '"statusCode":400}',
        400,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final client = RegistrationApiClient(httpClient: httpClient);
    addTearDown(httpClient.close);

    await expectLater(
      client.register(
        const RegistrationDraft(
          role: ChooseRoleOption.customer,
          customerType: CustomerType.individual,
        ),
      ),
      throwsA(
        isA<RegistrationApiException>()
            .having(
              (error) => error.kind,
              'kind',
              RegistrationFailureKind.validationError,
            )
            .having((error) => error.code, 'code', 'validation_error')
            .having((error) => error.field, 'field', 'CustomerType'),
      ),
    );
  });

  test('designer payload sends only designer values as typed JSON', () {
    final payload = RegistrationApiClient.buildPayload(
      const RegistrationDraft(
        role: ChooseRoleOption.designer,
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.com',
        mobileNumber: '1012345678',
        specialization: '  Couture ',
        bio: '  Hand-finished evening wear. ',
        experienceYears: ' 7 ',
        factoryName: 'ignored factory',
        country: 'ignored country',
        productionCapacityPerMonth: '900',
      ),
    );

    expect(payload['role'], 2);
    expect(payload['customerType'], isNull);
    expect(payload['specialization'], 'Couture');
    expect(payload['bio'], 'Hand-finished evening wear.');
    expect(payload['experienceYears'], 7);
    expect(payload['factoryName'], isNull);
    expect(payload['country'], isNull);
    expect(payload['city'], isNull);
    expect(payload['address'], isNull);
    expect(payload['productionCapacityPerMonth'], isNull);
  });

  test('factory payload sends only factory values and integer capacity', () {
    final payload = RegistrationApiClient.buildPayload(
      const RegistrationDraft(
        role: ChooseRoleOption.factoryTailor,
        firstName: 'Nour',
        lastName: 'Hassan',
        email: 'nour@example.com',
        mobileNumber: '501234567',
        specialization: 'ignored specialization',
        bio: 'ignored bio',
        experienceYears: '12',
        factoryName: '  Atelier Nour ',
        country: ' Egypt ',
        city: ' Cairo ',
        address: ' 12 Nile Street ',
        productionCapacityPerMonth: ' 450 ',
      ),
    );

    expect(payload['role'], 3);
    expect(payload['customerType'], isNull);
    expect(payload['factoryName'], 'Atelier Nour');
    expect(payload['country'], 'Egypt');
    expect(payload['city'], 'Cairo');
    expect(payload['address'], '12 Nile Street');
    expect(payload['productionCapacityPerMonth'], 450);
    expect(payload['specialization'], isNull);
    expect(payload['bio'], isNull);
    expect(payload['experienceYears'], isNull);
  });

  test('business customer still sends null role-specific profile fields', () {
    final payload = RegistrationApiClient.buildPayload(
      const RegistrationDraft(
        role: ChooseRoleOption.customer,
        customerType: CustomerType.business,
        specialization: 'ignored',
        factoryName: 'ignored',
        productionCapacityPerMonth: '10',
      ),
    );

    expect(payload['role'], 1);
    expect(payload['customerType'], 1);
    expect(payload['specialization'], isNull);
    expect(payload['factoryName'], isNull);
    expect(payload['productionCapacityPerMonth'], isNull);
  });

  test('non-numeric optional integers are sent as null, not fabricated', () {
    final payload = RegistrationApiClient.buildPayload(
      const RegistrationDraft(
        role: ChooseRoleOption.factoryTailor,
        experienceYears: 'many',
        productionCapacityPerMonth: 'lots',
      ),
    );

    expect(payload['experienceYears'], isNull);
    expect(payload['productionCapacityPerMonth'], isNull);
  });

  test('400 validation_error keeps every field and backend message', () async {
    final httpClient = MockClient((_) async {
      return http.Response(
        '{"code":"validation_error","errors":['
        '{"field":"Specialization","errors":["\'Specialization\' must not be empty."]},'
        '{"field":"ExperienceYears","errors":["\'Experience Years\' must be greater than or equal to 0."]}'
        '],"statusCode":400,"errorMessage":"Some fields need your attention."}',
        400,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final client = RegistrationApiClient(httpClient: httpClient);
    addTearDown(httpClient.close);

    await expectLater(
      client.register(const RegistrationDraft(role: ChooseRoleOption.designer)),
      throwsA(
        isA<RegistrationApiException>()
            .having(
              (error) => error.kind,
              'kind',
              RegistrationFailureKind.validationError,
            )
            .having((error) => error.fieldErrors, 'fieldErrors', hasLength(2))
            .having(
              (error) => error.fieldErrors.last.normalizedField,
              'second field',
              'experienceyears',
            )
            .having(
              (error) => error.message,
              'message',
              'Some fields need your attention.',
            )
            .having(
              (error) => error.diagnosticSummary,
              'safe summary',
              allOf(
                contains('validationError'),
                contains('specialization'),
                isNot(contains('must not be empty')),
              ),
            ),
      ),
    );
  });

  test('409 duplicate email and phone expose dedicated flags', () async {
    Future<RegistrationApiException> registerWith(
      http.Response response,
    ) async {
      final httpClient = MockClient((_) async => response);
      final client = RegistrationApiClient(httpClient: httpClient);
      addTearDown(httpClient.close);
      try {
        await client.register(
          const RegistrationDraft(role: ChooseRoleOption.customer),
        );
        fail('expected a 409');
      } on RegistrationApiException catch (error) {
        return error;
      }
    }

    final emailConflict = await registerWith(
      http.Response(
        jsonEncode({
          'code': 'duplicate_email',
          'errorMessage': 'Email already exists',
          'statusCode': 409,
        }),
        409,
        headers: const {'content-type': 'application/json'},
      ),
    );
    expect(emailConflict.isDuplicateAccount, isTrue);
    expect(emailConflict.isDuplicateEmail, isTrue);
    expect(emailConflict.isDuplicatePhone, isFalse);

    final phoneConflict = await registerWith(
      http.Response(
        '{"code":"conflict","errors":[{"field":"PhoneNumber",'
        '"errors":["The phone number is already registered."]}],'
        '"statusCode":409}',
        409,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    expect(phoneConflict.isDuplicateEmail, isFalse);
    expect(phoneConflict.isDuplicatePhone, isTrue);
    expect(phoneConflict.fieldErrors.single.field, 'PhoneNumber');
  });

  test('401, 500 and network failures map to recoverable kinds', () async {
    Future<RegistrationFailureKind> registerWith(http.Client httpClient) async {
      final client = RegistrationApiClient(httpClient: httpClient);
      addTearDown(client.close);
      try {
        await client.register(
          const RegistrationDraft(role: ChooseRoleOption.customer),
        );
        fail('expected a failure');
      } on RegistrationApiException catch (error) {
        return error.kind;
      }
    }

    expect(
      await registerWith(
        MockClient((_) async => http.Response('{"statusCode":401}', 401)),
      ),
      RegistrationFailureKind.unauthorized,
    );
    expect(
      await registerWith(
        MockClient((_) async => http.Response('<html>boom</html>', 503)),
      ),
      RegistrationFailureKind.server,
    );
    expect(
      await registerWith(
        MockClient((_) async => throw http.ClientException('offline')),
      ),
      RegistrationFailureKind.network,
    );
  });

  test('malformed 400 body stays a validation error with no field', () async {
    final httpClient = MockClient((_) async {
      return http.Response('not json', 400);
    });
    final client = RegistrationApiClient(httpClient: httpClient);
    addTearDown(httpClient.close);

    await expectLater(
      client.register(const RegistrationDraft(role: ChooseRoleOption.customer)),
      throwsA(
        isA<RegistrationApiException>()
            .having(
              (error) => error.kind,
              'kind',
              RegistrationFailureKind.validationError,
            )
            .having((error) => error.fieldErrors, 'fieldErrors', isEmpty)
            .having((error) => error.field, 'field', isNull),
      ),
    );
  });

  test('201 response parser accepts JSON text and decoded objects', () {
    expect(
      RegistrationApiClient.parseSuccessResponse(_account).id,
      _account['id'],
    );
    expect(
      RegistrationApiClient.parseSuccessResponse(_account).accountStatus,
      _account['accountStatus'],
    );
    expect(
      RegistrationApiClient.parseSuccessResponse(
        '{"id":"${_account['id']}","name":"Ada Lovelace",'
        '"email":"ada@example.com","role":2,"accountStatus":0}',
      ).email,
      'ada@example.com',
    );
  });

  test(
    '201 parser accepts string roles and unrecognized statuses without guessing',
    () {
      final account = RegistrationApiClient.parseSuccessResponse({
        'id': _account['id'],
        'name': 'Ada Lovelace',
        'email': 'ada@example.com',
        'role': 'Customer',
        'accountStatus': 'Pending',
      });

      expect(account.email, 'ada@example.com');
      expect(account.id, _account['id']);
      expect(account.name, 'Ada Lovelace');
      expect(account.role, 1);
      expect(account.accountStatus, isNull);
    },
  );

  test('201 parser preserves integer roles and statuses', () {
    final account = RegistrationApiClient.parseSuccessResponse({
      'id': _account['id'],
      'name': 'Ada Lovelace',
      'email': 'ada@example.com',
      'role': 2,
      'accountStatus': 17,
    });

    expect(account.role, 2);
    expect(account.accountStatus, 17);
  });

  test('empty and malformed 201 bodies require a validated fallback email', () {
    for (final body in ['', 'not json', '{}']) {
      expect(
        () => RegistrationApiClient.parseSuccessResponse(body),
        throwsA(
          isA<RegistrationApiException>().having(
            (error) => error.kind,
            'kind',
            RegistrationFailureKind.unreadableResponse,
          ),
        ),
      );

      final account = RegistrationApiClient.parseSuccessResponse(
        body,
        fallbackEmail: ' submitted@example.com ',
      );
      expect(account.email, 'submitted@example.com');
      expect(account.id, isNull);
      expect(account.role, isNull);
      expect(account.accountStatus, isNull);
    }
  });

  test(
    'empty 201 body falls back to the submitted email through register',
    () async {
      http.Request? sentRequest;
      final httpClient = MockClient((request) async {
        sentRequest = request;
        return http.Response(
          '',
          201,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(httpClient.close);
      final apiClient = RegistrationApiClient(httpClient: httpClient);

      final account = await apiClient.register(
        const RegistrationDraft(
          role: ChooseRoleOption.customer,
          email: ' submitted@example.com ',
        ),
      );

      expect(jsonDecode(sentRequest!.body)['email'], 'submitted@example.com');
      expect(account.email, 'submitted@example.com');
      expect(account.id, isNull);
    },
  );

  test(
    'a timed out registration request is not retried automatically',
    () async {
      var requestCount = 0;
      final pendingResponse = Completer<http.Response>();
      final httpClient = MockClient((_) {
        requestCount++;
        return pendingResponse.future;
      });
      final apiClient = RegistrationApiClient(
        httpClient: httpClient,
        timeout: const Duration(milliseconds: 10),
      );
      addTearDown(httpClient.close);

      await expectLater(
        apiClient.register(
          const RegistrationDraft(role: ChooseRoleOption.customer),
        ),
        throwsA(
          isA<RegistrationApiException>().having(
            (error) => error.kind,
            'kind',
            RegistrationFailureKind.timeout,
          ),
        ),
      );
      expect(requestCount, 1);
    },
  );
}
