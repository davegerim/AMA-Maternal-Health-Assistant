import 'package:flutter/material.dart';

class AppTheme {
  // New refined color palette inspired by the logo
  static const Color deepViolet = Color(0xFF4A3B6B);
  static const Color richGold = Color(0xFFD4A574);
  static const Color warmGold = Color(0xFFF4C430);
  static const Color lightGold = Color(0xFFFFF8DC);
  static const Color softCream = Color(0xFFFAF7F0);
  static const Color darkViolet = Color(0xFF2D1B3D);
  static const Color accentOrange = Color(0xFFE67E22);
  static const Color softPeach = Color(0xFFFDEDEC);

  // Medical status colors
  static const Color successGreen = Color(0xFF27AE60);
  static const Color warningOrange = Color(0xFFE67E22);
  static const Color dangerRed = Color(0xFFE74C3C);
  static const Color infoBlue = Color(0xFF3498DB);

  // Additional colors for compatibility
  static const Color primaryTeal = Color(0xFF4A3B6B);
  static const Color darkTeal = Color(0xFF2D1B3D);
  static const Color lightTeal = Color(0xFF6B5B7B);
  static const Color primaryGold = Color(0xFFD4A574);
  static const Color accentPurple = Color(0xFF9B59B6);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      primaryColor: deepViolet,
      scaffoldBackgroundColor: softCream,
      colorScheme: const ColorScheme.light(
        primary: deepViolet,
        secondary: richGold,
        surface: Colors.white,
        onPrimary: Colors.white,
        onSecondary: darkViolet,
        onSurface: darkViolet,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: darkViolet),
        titleTextStyle: TextStyle(
          color: darkViolet,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: deepViolet,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: deepViolet.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 8,
        shadowColor: deepViolet.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: richGold.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: richGold.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: deepViolet, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  // Gradient definitions
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepViolet, richGold],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmGold, richGold],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [dangerRed, warningOrange],
  );

  // Additional gradients for compatibility
  static const LinearGradient goldenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmGold, richGold],
  );

  static const LinearGradient motherlyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepViolet, richGold],
  );

  static const LinearGradient radiantMotherGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [richGold, warmGold],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepViolet, accentOrange],
  );

  static const LinearGradient sunriseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [softCream, lightGold],
  );
}
