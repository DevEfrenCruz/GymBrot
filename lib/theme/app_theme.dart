import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF007BFF);
  static const Color successColor = Color(0xFF04CE4B);
  static const Color backgroundColor = Color(0xFFEAE8E8);
  static const Color cardColor = Colors.white;
  static const Color primaryTextColor = Colors.black;
  static const Color secondaryTextColor = Color(0xFF555555);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: successColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
}
