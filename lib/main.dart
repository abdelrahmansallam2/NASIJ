import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/app/settings/app_settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final settingsController = AppSettingsController(preferences: preferences);
  await settingsController.load();
  runApp(NasijApp(settingsController: settingsController));
}
