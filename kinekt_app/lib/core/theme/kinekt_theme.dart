import 'package:flutter/material.dart';

/// Leap Fitness Group - Inspired High-Voltage Dark Theme & Design System
/// Characterized by athletic dark charcoal/obsidian surfaces, fiery flame orange-red
/// call-to-actions, electric cyan pose tracking accents, and motivational typography.
class KinektTheme {
  // --- Leap Fitness Primary & Accent Colors ---
  static const Color leapFlame = Color(0xFFFF3D00); // High-voltage flame CTA
  static const Color leapRed = Color(0xFFFF5252); // Energy crimson
  static const Color leapOrange = Color(0xFFFF7A00); // Calorie / HIIT accent
  static const Color leapCyan = Color(0xFF00E5FF); // Electric Cyan / BlazePose tracker
  static const Color leapBlue = Color(0xFF2979FF); // Tech blue
  static const Color leapGreen = Color(0xFF00E676); // Success checkmark & perfect form
  static const Color leapYellow = Color(0xFFFFD600); // Streak fire & lightning bolts
  static const Color leapPurple = Color(0xFF7C4DFF); // Yoga & Mobility zen accent

  // Aliases for compatibility
  static const Color emeraldAligned = leapGreen;
  static const Color coralFault = leapRed;
  static const Color amberWarning = leapYellow;
  static const Color navyAccent = leapBlue;

  // --- Dark Athletic Surfaces (Obsidian & Charcoal) ---
  static const Color darkBg = Color(0xFF0C0E14); // Deep pitch sports background
  static const Color darkSurface = Color(0xFF141923); // Elevated athletic card
  static const Color darkSurfaceElevated = Color(0xFF1E2534); // Higher elevation card
  static const Color darkBorder = Color(0xFF263246); // High-tech subtle border
  static const Color darkBorderActive = Color(0xFF3B4D6B); // Focused border

  // --- Translucent HUD Overlays ---
  static const Color hudOverlayBg = Color(0xDC090B10);
  static const Color hudPillBg = Color(0xB3141923);

  // --- Gradients ---
  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFFFF3D00), Color(0xFFFF7A00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanElectricGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0xFF0072FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenSuccessGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient yellowStreakGradient = LinearGradient(
    colors: [Color(0xFFFFD600), Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleZenGradient = LinearGradient(
    colors: [Color(0xFF7C4DFF), Color(0xFFE040FB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF171D2A), Color(0xFF11151F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    colors: [Color(0x2200E5FF), Color(0x0500E5FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // --- Theme Configuration ---
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: leapFlame,
        secondary: leapCyan,
        tertiary: leapGreen,
        error: leapRed,
        surface: darkSurface,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: darkBorder, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: leapFlame,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: leapFlame.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
