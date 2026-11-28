import 'choose_role_option.dart';

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    this.firstName = '',
    this.lastName = '',
  });

  final ChooseRoleOption role;
  final String firstName;
  final String lastName;

  RegistrationDraft copyWith({
    ChooseRoleOption? role,
    String? firstName,
    String? lastName,
  }) {
    return RegistrationDraft(
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
    );
  }
}
