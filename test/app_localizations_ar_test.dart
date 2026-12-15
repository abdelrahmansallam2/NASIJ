import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/l10n/app_localizations.dart';

void main() {
  test('Arabic app title and splash caption are valid UTF-8 text', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ar'));

    expect(l10n.appTitle, 'نسيج');
    expect(l10n.splashCaption, 'لكل خيط بداية.');
  });
}
