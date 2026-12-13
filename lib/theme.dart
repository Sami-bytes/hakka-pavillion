import 'package:flutter/material.dart';

/// Brand colours taken from the Hakka Pavillion logo.
const Color kHakkaRed = Color(0xFF781E26);
const Color kHakkaCream = Color(0xFFF4EADC);
const Color kHakkaGold = Color(0xFFD4A017);

/// Builds the app-wide theme so every screen shares the restaurant's look.
ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: kHakkaRed,
    primary: kHakkaRed,
    secondary: kHakkaGold,
    surface: kHakkaCream,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: kHakkaCream,
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      centerTitle: true,
    ),
  );
}