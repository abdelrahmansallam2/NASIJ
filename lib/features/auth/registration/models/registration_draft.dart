import 'choose_role_option.dart';

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.callingCode = '+20',
    this.mobileNumber = '',
  });

  final ChooseRoleOption role;
  final String firstName;
  final String lastName;
  final String email;
  final String callingCode;
  final String mobileNumber;

  RegistrationDraft copyWith({
    ChooseRoleOption? role,
    String? firstName,
    String? lastName,
    String? email,
    String? callingCode,
    String? mobileNumber,
  }) {
    return RegistrationDraft(
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      callingCode: callingCode ?? this.callingCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
    );
  }
}
