import 'choose_role_option.dart';

enum CustomerType { individual, business }

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.callingCode = '+20',
    this.mobileNumber = '',
    this.password = '',
    this.confirmPassword = '',
    this.accountId,
    this.acceptedTerms = false,
    this.customerType,
    this.specialization = '',
    this.bio = '',
    this.experienceYears = '',
    this.factoryName = '',
    this.country = '',
    this.city = '',
    this.address = '',
    this.productionCapacityPerMonth = '',
  });

  final ChooseRoleOption role;
  final String firstName;
  final String lastName;
  final String email;
  final String callingCode;
  final String mobileNumber;
  final String password;
  final String confirmPassword;
  final String? accountId;
  final bool acceptedTerms;
  final CustomerType? customerType;
  final String specialization;
  final String bio;
  final String experienceYears;
  final String factoryName;
  final String country;
  final String city;
  final String address;
  final String productionCapacityPerMonth;

  bool get isCustomer => role == ChooseRoleOption.customer;
  bool get isDesigner => role == ChooseRoleOption.designer;
  bool get isFactoryTailor => role == ChooseRoleOption.factoryTailor;

  RegistrationDraft copyWith({
    ChooseRoleOption? role,
    String? firstName,
    String? lastName,
    String? email,
    String? callingCode,
    String? mobileNumber,
    String? password,
    String? confirmPassword,
    String? accountId,
    bool? acceptedTerms,
    CustomerType? customerType,
    bool clearCustomerType = false,
    String? specialization,
    String? bio,
    String? experienceYears,
    String? factoryName,
    String? country,
    String? city,
    String? address,
    String? productionCapacityPerMonth,
    bool clearRoleDetails = false,
  }) {
    final nextRole = role ?? this.role;
    final roleChanged = nextRole != this.role;
    // Any role change invalidates previously entered role-specific profile
    // data. Clearing it here prevents stale Designer or Factory values from
    // leaking into the next registration payload.
    final resetRoleDetails = roleChanged || clearRoleDetails;
    return RegistrationDraft(
      role: nextRole,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      callingCode: callingCode ?? this.callingCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      accountId: accountId ?? this.accountId,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      customerType: nextRole != ChooseRoleOption.customer || clearCustomerType
          ? null
          : customerType ?? this.customerType,
      specialization: resetRoleDetails
          ? ''
          : specialization ?? this.specialization,
      bio: resetRoleDetails ? '' : bio ?? this.bio,
      experienceYears: resetRoleDetails
          ? ''
          : experienceYears ?? this.experienceYears,
      factoryName: resetRoleDetails ? '' : factoryName ?? this.factoryName,
      country: resetRoleDetails ? '' : country ?? this.country,
      city: resetRoleDetails ? '' : city ?? this.city,
      address: resetRoleDetails ? '' : address ?? this.address,
      productionCapacityPerMonth: resetRoleDetails
          ? ''
          : productionCapacityPerMonth ?? this.productionCapacityPerMonth,
    );
  }
}
