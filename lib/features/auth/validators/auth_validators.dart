import 'package:nasij/l10n/app_localizations.dart';

class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value, AppLocalizations l10n) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.emailRequired;
    if (!_emailPattern.hasMatch(email)) return l10n.emailInvalid;
    return null;
  }
}
