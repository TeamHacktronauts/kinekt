import 'package:flutter/material.dart';

/// Leap Fitness Group - Home Workout Exact UI Theme & Design System
/// Context-aware accurate replica of the high-energy clean athletic white & royal-blue UI.
class KinektTheme {
  // --- Primary Brand & Accent Colors ---
  static const Color leapBlue = Color(0xFF0066FF); // Signature Leap Fitness Royal Blue
  static const Color leapBlueDark = Color(0xFF0052D4); // Gradient deep royal blue
  static const Color leapBlueLight = Color(0xFFE8F1FF); // Active tab/pill soft blue tint
  static const Color leapFlame = Color(0xFFFF3D00); // Streak flame / CTA accent
  static const Color leapRed = Color(0xFFFF4747); // Error / alert crimson
  static const Color leapOrange = Color(0xFFFF7A00); // Calorie / HIIT accent
  static const Color leapGreen = Color(0xFF00C853); // Success / verification green
  static const Color leapYellow = Color(0xFFFFD600); // Star / rating gold
  static const Color leapCyan = Color(0xFF00B0FF); // Sky blue secondary

  // --- PRO Badge Palette ---
  static const Color proBadgeBg = Color(0xFFFFEAD7); // Warm peach/gold pill bg
  static const Color proBadgeText = Color(0xFF924A00); // Warm bronze/amber text & crown

  // --- Surfaces & Neutral Palette ---
  static const Color bgLight = Color(0xFFF8F9FA); // Clean bright athletic canvas
  static const Color surfaceWhite = Color(0xFFFFFFFF); // Pure white cards & containers
  static const Color surfaceMuted = Color(0xFFF1F3F6); // Pill & input field light grey
  static const Color borderLight = Color(0xFFE5E7EB); // Subtle border
  static const Color borderSubtle = Color(0xFFEEF2F6); // Ultra light card outline
  static const Color dividerColor = Color(0xFFF3F4F6); // Section divider

  // --- Text Colors ---
  static const Color textBlack = Color(0xFF111827); // Bold headers & primary titles
  static const Color textDark = Color(0xFF1F2937); // Standard body text
  static const Color textMuted = Color(0xFF6B7280); // Subtitles, durations, exercises count
  static const Color textPlaceholder = Color(0xFF9CA3AF); // Search & input placeholder

  // --- Backward compatibility aliases for existing detector / HUD layers ---
  static const Color darkBg = Color(0xFFF8F9FA);
  static const Color darkSurface = Color(0xFFFFFFFF);
  static const Color darkSurfaceElevated = Color(0xFFF1F3F6);
  static const Color darkBorder = Color(0xFFE5E7EB);
  static const Color darkBorderActive = Color(0xFF0066FF);
  static const Color emeraldAligned = leapGreen;
  static const Color coralFault = leapRed;
  static const Color amberWarning = leapYellow;
  static const Color navyAccent = leapBlue;
  static const Color hudOverlayBg = Color(0xD8000000);
  static const Color hudPillBg = Color(0xB3141923);

  // --- Signature Gradients ---
  static const LinearGradient blueCardGradient = LinearGradient(
    colors: [Color(0xFF0066FF), Color(0xFF004FD6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyCardGradient = LinearGradient(
    colors: [Color(0xFFD4EBF9), Color(0xFFBAE0F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFFFF3D00), Color(0xFFFF7A00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // --- Theme Configuration (Exact Light Theme Default) ---
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgLight,
      colorScheme: const ColorScheme.light(
        primary: leapBlue,
        secondary: leapCyan,
        surface: surfaceWhite,
        error: leapRed,
        onPrimary: Colors.white,
        onSurface: textBlack,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceWhite,
        foregroundColor: textBlack,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textBlack,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(color: textBlack),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1.0),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: leapBlue,
        unselectedItemColor: Color(0xFF8E95A2),
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  // Fallback dark theme alias returning light theme or tuned dark
  static ThemeData get darkTheme => lightTheme;
}
