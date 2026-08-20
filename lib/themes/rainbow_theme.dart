import 'package:flutter/material.dart';

class RainbowTheme {
  static const red = Color(0xFFF66E6E);
  static const orange = Color(0xFFF6B36E);
  static const yellow = Color(0xFFF5F66E);
  static const blue = Color(0xFF6EF3F6);
  static const purple = Color(0xFF9C6EF6);

  static ThemeData theme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: yellow,
    primaryColor: red,
    appBarTheme: const AppBarTheme(
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Colors.black),
      bodyLarge: TextStyle(color: Colors.white),
    ),
    colorScheme: const ColorScheme.light(
      primary: red,
      secondary: purple,
    ),
  );
}
