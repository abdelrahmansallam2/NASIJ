import 'choose_role_option.dart';

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.callingCode = '+20',
    this.mobileNumber = '',
    this.password = '',
    this.acceptedTerms = false,
  });

  final ChooseRoleOption role;
  final String firstName;
  final String lastName;
  final String email;
  final String callingCode;
  final String mobileNumber;
  final String password;
  final bool acceptedTerms;

  RegistrationDraft copyWith({
    ChooseRoleOption? role,
    String? firstName,
    String? lastName,
    String? email,
    String? callingCode,
    String? mobileNumber,
    String? password,
    bool? acceptedTerms,
  }) {
    return RegistrationDraft(
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      callingCode: callingCode ?? this.callingCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      password: password ?? this.password,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    );
  }
}
