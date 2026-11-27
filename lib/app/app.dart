import 'package:flutter/material.dart';
import 'package:nasij/app/settings/app_settings_controller.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

class NasijApp extends StatefulWidget {
  const NasijApp({super.key, this.settingsController});

  final AppSettingsController? settingsController;

  @visibleForTesting
  static const String settingsStorageKeyPrefix = 'settings.';

  @override
  State<NasijApp> createState() => _NasijAppState();
}

class _NasijAppState extends State<NasijApp> {
  late final AppSettingsController _settingsController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.settingsController == null;
    _settingsController = widget.settingsController ?? AppSettingsController();
    if (!_settingsController.isLoaded) {
      _settingsController.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _settingsController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settingsController,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settingsController.themeMode,
          locale: _settingsController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SplashScreen(),
        );
      },
    );
  }
}
