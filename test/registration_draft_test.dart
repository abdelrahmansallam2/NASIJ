import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';

const _designerDraft = RegistrationDraft(
  role: ChooseRoleOption.designer,
  firstName: 'Ada',
  lastName: 'Lovelace',
  email: 'ada@example.com',
  callingCode: '+20',
  mobileNumber: '1012345678',
  password: 'Secret123!',
  confirmPassword: 'Secret123!',
  acceptedTerms: true,
  customerType: CustomerType.business,
  specialization: 'Couture',
  bio: 'Evening wear.',
  experienceYears: '7',
);

const _factoryDraft = RegistrationDraft(
  role: ChooseRoleOption.factoryTailor,
  firstName: 'Nour',
  lastName: 'Hassan',
  email: 'nour@example.com',
  password: 'Secret123!',
  confirmPassword: 'Secret123!',
  acceptedTerms: true,
  factoryName: 'Atelier Nour',
  country: 'Egypt',
  city: 'Cairo',
  address: '12 Nile Street',
  productionCapacityPerMonth: '450',
);

void main() {
  test('same-role copyWith preserves every role-specific field', () {
    final copy = _designerDraft.copyWith(email: 'new@example.com');

    expect(copy.role, ChooseRoleOption.designer);
    expect(copy.email, 'new@example.com');
    expect(copy.specialization, 'Couture');
    expect(copy.bio, 'Evening wear.');
    expect(copy.experienceYears, '7');
  });

  test(
    'role change clears stale Designer and Factory data but keeps common data',
    () {
      final changed = _designerDraft.copyWith(
        role: ChooseRoleOption.factoryTailor,
      );

      expect(changed.role, ChooseRoleOption.factoryTailor);
      // Common profile and credential fields survive.
      expect(changed.firstName, 'Ada');
      expect(changed.lastName, 'Lovelace');
      expect(changed.email, 'ada@example.com');
      expect(changed.callingCode, '+20');
      expect(changed.mobileNumber, '1012345678');
      expect(changed.password, 'Secret123!');
      expect(changed.confirmPassword, 'Secret123!');
      expect(changed.acceptedTerms, isTrue);
      // Role-specific and customer-only fields are cleared.
      expect(changed.specialization, isEmpty);
      expect(changed.bio, isEmpty);
      expect(changed.experienceYears, isEmpty);
      expect(changed.factoryName, isEmpty);
      expect(changed.country, isEmpty);
      expect(changed.city, isEmpty);
      expect(changed.address, isEmpty);
      expect(changed.productionCapacityPerMonth, isEmpty);
      expect(changed.customerType, isNull);
    },
  );

  test('factory to customer clears factory fields and sets customer type', () {
    final changed = _factoryDraft.copyWith(
      role: ChooseRoleOption.customer,
      customerType: CustomerType.individual,
    );

    expect(changed.factoryName, isEmpty);
    expect(changed.country, isEmpty);
    expect(changed.city, isEmpty);
    expect(changed.address, isEmpty);
    expect(changed.productionCapacityPerMonth, isEmpty);
    expect(changed.customerType, CustomerType.individual);
  });

  test('non-customer drafts never retain a customer type', () {
    final changed = _factoryDraft.copyWith(customerType: CustomerType.business);

    expect(changed.customerType, isNull);
  });

  test('clearRoleDetails resets role data without changing the role', () {
    final cleared = _factoryDraft.copyWith(clearRoleDetails: true);

    expect(cleared.role, ChooseRoleOption.factoryTailor);
    expect(cleared.factoryName, isEmpty);
    expect(cleared.productionCapacityPerMonth, isEmpty);
    // Common fields still survive an explicit details reset.
    expect(cleared.email, 'nour@example.com');
    expect(cleared.acceptedTerms, isTrue);
  });
}
