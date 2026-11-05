import 'package:flutter/material.dart';

class FolioTheme {
  // Brand & Aesthetic Colors (Warm Editorial Literary)
  static const Color surface = Color(0xFFFCF9F8);
  static const Color surfaceContainer = Color(0xFFF3EFEA);
  static const Color surfaceContainerLow = Color(0xFFF6F3F2);
  static const Color surfaceContainerHighest = Color(0xFFE5E2E1);
  static const Color surfaceElevated = Color(0xFFFFFFFF);

  static const Color primary = Color(0xFF173428); // Bookish Deep Pine / Sage
  static const Color primaryContainer = Color(0xFF2E4B3E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF9ABAA9);

  static const Color secondary = Color(0xFF994619); // Warm Terracotta
  static const Color secondaryContainer = Color(0xFFFF9561);
  static const Color onSecondary = Color(0xFFFFFFFF);

  static const Color onSurface = Color(0xFF1B1B1C); // Charcoal Slate
  static const Color onSurfaceVariant = Color(0xFF57534E); // Muted Umber
  static const Color borderLinen = Color(0xFFE6E1DA); // Hairline neutral divider

  static const Color readerBackground = Color(0xFF162E23); // Dark forest ambient for reader

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: surface,
      colorScheme: const ColorScheme.light(
        surface: surface,
        primary: primary,
        secondary: secondary,
        onSurface: onSurface,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        secondaryContainer: secondaryContainer,
      ),
      fontFamily: 'serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: onSurfaceVariant,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}

