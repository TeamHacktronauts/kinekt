import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Kinetic Pulse — HOME WORKOUT design system.
///
/// Exact Material-3 token set extracted from the supplied HTML screens:
/// primary-container #0056F6, primary #0041C0, secondary #B9082C,
/// tertiary #6F4500, surface #F9F9FE, surface-container-low #F3F3F9,
/// surface-container-lowest #FFFFFF. Outfit for display/stat/timer type,
/// Inter for body and label type.
class KinektTheme {
  // ---------------------------------------------------------------------------
  // CORE KINETIC PULSE TOKENS
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFF0041C0);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF0056F6);
  static const Color onPrimaryContainer = Color(0xFFDFE4FF);
  static const Color primaryFixed = Color(0xFFDCE1FF);
  static const Color primaryFixedDim = Color(0xFFB6C4FF);
  static const Color onPrimaryFixed = Color(0xFF00164F);
  static const Color onPrimaryFixedVariant = Color(0xFF003BAF);
  static const Color inversePrimary = Color(0xFFB6C4FF);

  static const Color secondary = Color(0xFFB9082C);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFDD2D42);
  static const Color onSecondaryContainer = Color(0xFFFFFBFF);
  static const Color secondaryFixed = Color(0xFFFFDAD9);
  static const Color secondaryFixedDim = Color(0xFFFFB3B2);
  static const Color onSecondaryFixed = Color(0xFF410008);
  static const Color onSecondaryFixedVariant = Color(0xFF920020);

  static const Color tertiary = Color(0xFF6F4500);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF8F5B00);
  static const Color onTertiaryContainer = Color(0xFFFFE0BE);
  static const Color tertiaryFixed = Color(0xFFFFDDB7);
  static const Color tertiaryFixedDim = Color(0xFFFFB95D);
  static const Color onTertiaryFixed = Color(0xFF2A1700);
  static const Color onTertiaryFixedVariant = Color(0xFF653E00);

  static const Color surface = Color(0xFFF9F9FE);
  static const Color surfaceDim = Color(0xFFD9DADF);
  static const Color surfaceBright = Color(0xFFF9F9FE);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF3F3F9);
  static const Color surfaceContainer = Color(0xFFEDEDF3);
  static const Color surfaceContainerHigh = Color(0xFFE8E8ED);
  static const Color surfaceContainerHighest = Color(0xFFE2E2E7);
  static const Color surfaceVariant = Color(0xFFE2E2E7);
  static const Color onSurface = Color(0xFF1A1C20);
  static const Color onBackground = Color(0xFF1A1C20);
  static const Color onSurfaceVariant = Color(0xFF434656);
  static const Color inverseSurface = Color(0xFF2E3035);
  static const Color inverseOnSurface = Color(0xFFF0F0F6);
  static const Color outline = Color(0xFF737687);
  static const Color outlineVariant = Color(0xFFC3C5D9);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color success = Color(0xFF00875A);
  static const Color successContainer = Color(0xFFD7F5E9);
  static const Color warning = Color(0xFFB26A00);
  static const Color warningContainer = Color(0xFFFFF1D6);
  static const Color info = Color(0xFF0056F6);
  static const Color infoContainer = Color(0xFFE5EDFF);

  // ---------------------------------------------------------------------------
  // TYPOGRAPHY — Outfit display / Inter body
  // ---------------------------------------------------------------------------
  static TextStyle _outfit(double size, double height, FontWeight weight,
          {double letterSpacing = 0, Color? color}) =>
      GoogleFonts.outfit(
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? onSurface,
      );

  static TextStyle _inter(double size, double height, FontWeight weight,
          {double letterSpacing = 0, Color? color}) =>
      GoogleFonts.inter(
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? onSurface,
      );

  static TextStyle get displayHero =>
      _outfit(48, 54, FontWeight.w900, letterSpacing: -1.2);
  static TextStyle get timerDisplay =>
      _outfit(56, 60, FontWeight.w900, letterSpacing: -1.0);
  static TextStyle get headlineLg =>
      _outfit(30, 36, FontWeight.w800, letterSpacing: -0.6);
  static TextStyle get headlineMd =>
      _outfit(22, 28, FontWeight.w800, letterSpacing: -0.3);
  static TextStyle get headlineSm =>
      _outfit(18, 24, FontWeight.w700, letterSpacing: -0.2);
  static TextStyle get statCounter =>
      _outfit(26, 30, FontWeight.w800, letterSpacing: -0.3);
  static TextStyle get labelLg =>
      _inter(14, 18, FontWeight.w700, letterSpacing: 0.1);
  static TextStyle get labelMd =>
      _inter(12, 16, FontWeight.w600, letterSpacing: 0.1);
  static TextStyle get labelSm =>
      _inter(11, 14, FontWeight.w600, letterSpacing: 0.2);
  static TextStyle get bodyLg =>
      _inter(16, 24, FontWeight.w500, letterSpacing: 0);
  static TextStyle get bodyMd =>
      _inter(14, 20, FontWeight.w400, letterSpacing: 0);
  static TextStyle get bodySm =>
      _inter(12, 16, FontWeight.w400, letterSpacing: 0);

  // ---------------------------------------------------------------------------
  // BACKWARD-COMPATIBLE ALIASES (existing screens reference these names)
  // ---------------------------------------------------------------------------
  static const Color leapBlue = primaryContainer;
  static const Color leapBlueDark = primary;
  static const Color leapBlueLight = primaryFixed;
  static const Color leapFlame = secondary;
  static const Color leapRed = error;
  static const Color leapOrange = tertiaryContainer;
  static const Color leapGreen = success;
  static const Color leapYellow = tertiaryFixedDim;
  static const Color leapCyan = Color(0xFF00A3FF);

  static const Color proBadgeBg = tertiaryFixed;
  static const Color proBadgeText = tertiary;

  static const Color bgLight = surface;
  static const Color surfaceWhite = surfaceContainerLowest;
  static const Color surfaceMuted = surfaceContainerLow;
  static const Color borderLight = outlineVariant;
  static const Color borderSubtle = surfaceContainer;
  static const Color dividerColor = surfaceContainer;

  static const Color textBlack = onSurface;
  static const Color textDark = onSurface;
  static const Color textMuted = onSurfaceVariant;
  static const Color textPlaceholder = outline;

  static const Color darkBg = surface;
  static const Color darkSurface = surfaceContainerLowest;
  static const Color darkSurfaceElevated = surfaceContainerLow;
  static const Color darkBorder = outlineVariant;
  static const Color darkBorderActive = primaryContainer;
  static const Color emeraldAligned = success;
  static const Color coralFault = secondary;
  static const Color amberWarning = tertiaryFixedDim;
  static const Color navyAccent = primaryContainer;
  static const Color hudOverlayBg = Color(0xD8000000);
  static const Color hudPillBg = Color(0xB3141923);

  // ---------------------------------------------------------------------------
  // GRADIENTS
  // ---------------------------------------------------------------------------
  static const LinearGradient blueCardGradient = LinearGradient(
    colors: [primaryContainer, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyCardGradient = LinearGradient(
    colors: [Color(0xFFE8F0FF), Color(0xFFD6E4FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF2E3035), Color(0xFF1A1C20)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flameGradient = LinearGradient(
    colors: [secondary, secondaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ---------------------------------------------------------------------------
  // THEME
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: surface,
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainerHighest: surfaceContainerHighest,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        inverseSurface: inverseSurface,
        onInverseSurface: inverseOnSurface,
        inversePrimary: inversePrimary,
        surfaceTint: primaryContainer,
      ),
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      displayLarge: displayHero,
      displayMedium: _outfit(40, 46, FontWeight.w900, letterSpacing: -1.0),
      displaySmall: _outfit(34, 40, FontWeight.w900, letterSpacing: -0.8),
      headlineLarge: headlineLg,
      headlineMedium: headlineMd,
      headlineSmall: headlineSm,
      titleLarge: _outfit(20, 26, FontWeight.w700),
      titleMedium: labelLg,
      titleSmall: labelMd,
      bodyLarge: bodyLg,
      bodyMedium: bodyMd,
      bodySmall: bodySm,
      labelLarge: labelLg,
      labelMedium: labelMd,
      labelSmall: labelSm,
    );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface.withValues(alpha: 0.92),
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: headlineSm,
        iconTheme: const IconThemeData(color: onSurface),
        actionsIconTheme: const IconThemeData(color: onSurface),
        systemOverlayStyle: null,
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: surfaceContainer,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        hintStyle: bodyMd.copyWith(color: outline),
        prefixIconColor: outline,
        suffixIconColor: outline,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: primaryContainer, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: onPrimary,
          disabledBackgroundColor: outlineVariant,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: labelLg.copyWith(
            color: onPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: onPrimary,
          disabledBackgroundColor: outlineVariant,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: labelLg.copyWith(
            color: onPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryContainer,
          side: const BorderSide(color: outlineVariant),
          minimumSize: const Size(0, 48),
          textStyle: labelLg.copyWith(color: primaryContainer),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryContainer,
          textStyle: labelLg.copyWith(color: primaryContainer),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceContainerLow,
        selectedColor: primaryContainer,
        disabledColor: surfaceContainer,
        labelStyle: labelMd,
        secondaryLabelStyle: labelMd.copyWith(color: onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        showCheckmark: false,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceContainerLowest,
        selectedItemColor: primaryContainer,
        unselectedItemColor: onSurfaceVariant,
        selectedLabelStyle: labelSm.copyWith(
          fontWeight: FontWeight.w700,
          color: primaryContainer,
        ),
        unselectedLabelStyle: labelSm.copyWith(
          fontWeight: FontWeight.w500,
          color: onSurfaceVariant,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: inverseSurface,
        contentTextStyle: bodyMd.copyWith(color: inverseOnSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryContainer,
        linearTrackColor: surfaceContainer,
        circularTrackColor: surfaceContainer,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? onPrimary : outline),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? primaryContainer
                : surfaceContainerHighest),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      iconTheme: const IconThemeData(color: onSurface, size: 22),
    );
  }

  static ThemeData get darkTheme => lightTheme;
}

/// Friendly alias used by newer Kinetic Pulse widgets.
typedef KineticTheme = KinektTheme;
