import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsController extends ChangeNotifier {
  static const String _localeStorageKey = 'settings.localeCode';
  static const String _themeModeStorageKey = 'settings.themeMode';

  AppSettingsController({this.preferences});

  final SharedPreferences? preferences;
  SharedPreferences? _resolvedPreferences;
  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    if (_isLoaded) return;
    final prefs = preferences ?? await _getOrCreatePreferences();
    final localeCode = prefs.getString(_localeStorageKey);
    final themeModeName = prefs.getString(_themeModeStorageKey);

    _locale = _localeFromCode(localeCode) ?? const Locale('en');
    _themeMode = _themeModeFromName(themeModeName) ?? ThemeMode.system;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportsLocale(locale) || _locale == locale) return;
    _locale = Locale(locale.languageCode);
    notifyListeners();
    final prefs = preferences ?? await _getOrCreatePreferences();
    await prefs.setString(_localeStorageKey, _locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    if (_themeMode == themeMode) return;
    _themeMode = themeMode;
    notifyListeners();
    final prefs = preferences ?? await _getOrCreatePreferences();
    await prefs.setString(_themeModeStorageKey, themeMode.name);
  }

  static bool supportsLocale(Locale locale) {
    return locale.languageCode == 'en' || locale.languageCode == 'ar';
  }

  Future<SharedPreferences> _getOrCreatePreferences() async {
    final existing = _resolvedPreferences;
    if (existing != null) return existing;
    final prefs = await SharedPreferences.getInstance();
    _resolvedPreferences = prefs;
    return prefs;
  }

  static Locale? _localeFromCode(String? code) {
    if (code == null) return null;
    final locale = Locale(code);
    return supportsLocale(locale) ? locale : null;
  }

  static ThemeMode? _themeModeFromName(String? name) {
    for (final mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return null;
  }
}
