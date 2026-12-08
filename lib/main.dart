import 'package:flutter/material.dart';

import 'profile/profile_screen.dart';
import 'profile/profile_theme.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: NasijText.fontFamily,
        scaffoldBackgroundColor: NasijColors.background,
      ),
      home: const ProfileScreen(),
    ),
  );
}
