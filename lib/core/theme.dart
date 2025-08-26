// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class AppTheme {
  // Futuristic color palette
  static const primaryColor = Color(0xFF00D4FF); // Cyber blue
  static const secondaryColor = Color(0xFF7C3AED); // Purple
  static const accentColor = Color(0xFF10B981); // Emerald
  static const backgroundColor = Color(0xFF0A0A0F); // Deep dark
  static const surfaceColor = Color(0xFF1A1A24); // Dark surface
  static const cardColor = Color(0xFF1E1E2E); // Card background
  static const textColor = Colors.white;
  static const textSecondaryColor = Color(0xFF9CA3AF);

  // Gradient colors
  static const gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
  );

  static const gradientSecondary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
  );

  static const gradientAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9D50BB), Color(0xFF6E48AA)],
  );

  // Glass morphism effect
  static BoxDecoration get glassMorphism => BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    color: Colors.white.withOpacity(0.1),
    border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 10,
        offset: Offset(0, 5),
      ),
    ],
  );

  // Neon glow effect
  static BoxShadow get neonGlow => BoxShadow(
    color: primaryColor.withOpacity(0.5),
    blurRadius: 20,
    spreadRadius: 2,
  );
}

const blueAccent = Color(0xFF00D4FF);

final lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppTheme.primaryColor,
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: AppBarTheme(
    backgroundColor: AppTheme.primaryColor,
    foregroundColor: Colors.white,
    elevation: 0,
  ),
  colorScheme: ColorScheme.light(
    primary: AppTheme.primaryColor,
    secondary: AppTheme.secondaryColor,
  ),
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: AppTheme.primaryColor,
  scaffoldBackgroundColor: AppTheme.backgroundColor,
  appBarTheme: AppBarTheme(
    backgroundColor: AppTheme.backgroundColor,
    foregroundColor: AppTheme.textColor,
    elevation: 0,
  ),
  colorScheme: ColorScheme.dark(
    primary: AppTheme.primaryColor,
    secondary: AppTheme.secondaryColor,
    surface: AppTheme.surfaceColor,
  ),
);
