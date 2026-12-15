import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/services/registration_api_client.dart';
import 'package:nasij/features/auth/registration/services/registration_error_messages.dart';
import 'package:nasij/l10n/app_localizations.dart';

RegistrationApiException _validation(Map<String, List<String>> fields) {
  final fieldErrors = [
    for (final entry in fields.entries)
      RegistrationFieldError(field: entry.key, messages: entry.value),
  ];
  return RegistrationApiException(
    RegistrationFailureKind.validationError,
    fieldErrors: fieldErrors,
    field: fieldErrors.first.field,
    statusCode: 400,
  );
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('nonexistent required and overlong Designer fields map to copy', () {
    expect(
      RegistrationErrorMessages.fieldMessage(
        const RegistrationFieldError(
          field: 'Specialization',
          messages: ["'Specialization' must not be empty."],
        ),
        en,
      ),
      en.specializationRequired,
    );
    expect(
      RegistrationErrorMessages.fieldMessage(
        const RegistrationFieldError(
          field: 'Specialization',
          messages: [
            "'Specialization' must be 150 characters or fewer. You entered 151.",
          ],
        ),
        en,
      ),
      en.specializationTooLong,
    );
    expect(
      RegistrationErrorMessages.fieldMessage(
        const RegistrationFieldError(
          field: 'Bio',
          messages: ["'Bio' must be 2000 characters or fewer."],
        ),
        en,
      ),
      en.bioTooLong,
    );
    expect(
      RegistrationErrorMessages.fieldMessage(
        const RegistrationFieldError(
          field: 'ExperienceYears',
          messages: ['must be greater than or equal to 0'],
        ),
        en,
      ),
      en.experienceYearsInvalid,
    );
  });

  test('Factory field failures map to localized, actionable copy', () {
    final messages = RegistrationErrorMessages.fieldMessages(
      _validation({
        'FactoryName': ["'Factory Name' must not be empty."],
        'Country': ["'Country' must be 100 characters or fewer."],
        'City': ["'City' must not be empty."],
        'Address': ["'Address' must be 300 characters or fewer."],
        'ProductionCapacityPerMonth': [
          "'Production Capacity Per Month' must be greater than or equal to 0.",
        ],
      }),
      en,
    );

    expect(messages, [
      en.factoryNameRequired,
      en.countryTooLong,
      en.cityRequired,
      en.addressTooLong,
      en.productionCapacityInvalid,
    ]);
    // Literal backend text is never shown to the user.
    expect(messages.join(' '), isNot(contains('must not be empty')));
  });

  test('password failures identify the first missing rule', () {
    String? map(List<String> messages) =>
        RegistrationErrorMessages.fieldMessage(
          RegistrationFieldError(field: 'Password', messages: messages),
          en,
        );

    expect(
      map(['Password must contain at least one uppercase letter.']),
      en.passwordNeedsUppercase,
    );
    expect(
      map(['Password must contain at least one lowercase letter.']),
      en.passwordNeedsLowercase,
    );
    expect(
      map(['Password must contain at least one digit.']),
      en.passwordNeedsDigit,
    );
    expect(
      map(['Password must contain at least one special character.']),
      en.passwordNeedsSpecial,
    );
    expect(
      map(['The length of \'Password\' must be at least 8 characters.']),
      en.passwordTooShort,
    );
    expect(
      map(['The length of \'Password\' must be 128 characters or fewer.']),
      en.passwordTooLong,
    );
  });

  test(
    'general copy distinguishes conflicts, server, network and timeouts',
    () {
      String general(RegistrationFailureKind kind, {String? code}) =>
          RegistrationErrorMessages.general(
            RegistrationApiException(kind, code: code),
            en,
          );

      expect(
        general(RegistrationFailureKind.conflict, code: 'DUPLICATE_EMAIL'),
        en.registrationEmailConflict,
      );
      expect(
        general(RegistrationFailureKind.conflict, code: 'PHONE_ALREADY_EXISTS'),
        en.registrationPhoneConflict,
      );
      expect(
        general(RegistrationFailureKind.conflict, code: 'ACCOUNT_CONFLICT'),
        en.registrationConflict,
      );
      expect(
        general(RegistrationFailureKind.validationError),
        en.registrationFailed,
      );
      expect(
        general(RegistrationFailureKind.unauthorized),
        en.registrationUnauthorized,
      );
      expect(
        general(RegistrationFailureKind.server),
        en.registrationServerError,
      );
      expect(
        general(RegistrationFailureKind.network),
        en.registrationNetworkFailed,
      );
      expect(general(RegistrationFailureKind.timeout), en.registrationTimedOut);
      expect(
        general(RegistrationFailureKind.unreadableResponse),
        en.registrationResponseInvalid,
      );
    },
  );

  test('Arabic copy is localized for field and conflict feedback', () {
    expect(
      RegistrationErrorMessages.fieldMessage(
        const RegistrationFieldError(
          field: 'Specialization',
          messages: ['required'],
        ),
        ar,
      ),
      ar.specializationRequired,
    );
    expect(
      RegistrationErrorMessages.general(
        const RegistrationApiException(
          RegistrationFailureKind.conflict,
          code: 'duplicate_email',
        ),
        ar,
      ),
      ar.registrationEmailConflict,
    );
    expect(ar.registrationPhoneConflict, isNot(en.registrationPhoneConflict));
  });

  test('hasField normalizes backend field names', () {
    final error = _validation({
      'FactoryName': ['required'],
      'ProductionCapacityPerMonth': ['invalid'],
    });

    expect(
      RegistrationErrorMessages.hasField(error, const {'factoryname'}),
      isTrue,
    );
    expect(
      RegistrationErrorMessages.hasField(error, const {
        'productioncapacitypermonth',
      }),
      isTrue,
    );
    expect(
      RegistrationErrorMessages.hasField(error, const {'customertype'}),
      isFalse,
    );
  });

  test('unknown backend fields are ignored without leaking raw text', () {
    final error = _validation({
      'MysteryField': ['raw backend detail'],
    });

    expect(RegistrationErrorMessages.fieldMessages(error, en), isEmpty);
  });
}
