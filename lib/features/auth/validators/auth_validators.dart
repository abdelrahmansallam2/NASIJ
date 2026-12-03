import 'package:nasij/l10n/app_localizations.dart';

class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _digitPattern = RegExp(r'\d');
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _specialPattern = RegExp(r'[^A-Za-z0-9]');

  static const int nameMaxLength = 100;
  static const int specializationMaxLength = 150;
  static const int bioMaxLength = 2000;
  static const int factoryNameMaxLength = 150;
  static const int countryMaxLength = 100;
  static const int cityMaxLength = 100;
  static const int addressMaxLength = 300;
  static const int passwordMinLength = 8;
  static const int passwordMaxLength = 128;

  static String? email(String? value, AppLocalizations l10n) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.emailRequired;
    if (!_emailPattern.hasMatch(email)) return l10n.emailInvalid;
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    if ((value ?? '').isEmpty) return l10n.passwordRequired;
    return null;
  }

  /// Mirrors the registration password policy documented by the live API.
  static String? registrationPassword(String? value, AppLocalizations l10n) {
    final password = value ?? '';
    if (password.isEmpty) return l10n.passwordRequired;
    if (password.length < passwordMinLength) return l10n.passwordTooShort;
    if (password.length > passwordMaxLength) return l10n.passwordTooLong;
    if (!_uppercasePattern.hasMatch(password)) {
      return l10n.passwordNeedsUppercase;
    }
    if (!_lowercasePattern.hasMatch(password)) {
      return l10n.passwordNeedsLowercase;
    }
    if (!_digitPattern.hasMatch(password)) return l10n.passwordNeedsDigit;
    if (!_specialPattern.hasMatch(password)) return l10n.passwordNeedsSpecial;
    return null;
  }

  static String? confirmPassword(
    String? value,
    String password,
    AppLocalizations l10n,
  ) {
    if ((value ?? '').isEmpty) return l10n.confirmPasswordRequired;
    if (value != password) return l10n.passwordsDoNotMatch;
    return null;
  }

  static String? requiredText(
    String? value, {
    required String requiredMessage,
    String? tooLongMessage,
    int? maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return requiredMessage;
    if (maxLength != null && text.length > maxLength) {
      return tooLongMessage ?? requiredMessage;
    }
    return null;
  }

  static String? optionalText(
    String? value, {
    required String tooLongMessage,
    required int maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.length > maxLength) return tooLongMessage;
    return null;
  }

  static String? wholeNumber(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return requiredMessage;
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < 0) return invalidMessage;
    return null;
  }
}
