import 'package:nasij/l10n/app_localizations.dart';

class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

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

  static String? confirmPassword(
    String? value,
    String password,
    AppLocalizations l10n,
  ) {
    if ((value ?? '').isEmpty) return l10n.confirmPasswordRequired;
    if (value != password) return l10n.passwordsDoNotMatch;
    return null;
  }
}
