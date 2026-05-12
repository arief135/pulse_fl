import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// The visual language of Pulse.
///
/// We use a duotone palette: deep ink-indigo for surfaces, electric cyan
/// for the "tap" moment. Type is set in Inter (highly readable at small
/// sizes) with tabular figures for balances.
class AppTheme {
  AppTheme._();

  // --- Color tokens -------------------------------------------------------
  static const Color ink900 = Color(0xFF07081A);
  static const Color ink800 = Color(0xFF0F1130);
  static const Color ink700 = Color(0xFF1A1D45);
  static const Color ink600 = Color(0xFF2A2E63);
  static const Color ink100 = Color(0xFFE9EAF5);
  static const Color ink50 = Color(0xFFF6F7FC);

  static const Color pulse = Color(0xFF00E5FF); // primary accent
  static const Color pulseSoft = Color(0xFF7AF0FF);
  static const Color glow = Color(0xFF6B46C1); // secondary accent

  static const Color success = Color(0xFF34D399);
  static const Color danger = Color(0xFFFB7185);

  // --- Gradients ----------------------------------------------------------
  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ink900, ink800, ink700],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient pulseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pulse, glow],
  );

  // --- Text styles --------------------------------------------------------
  static TextTheme _textTheme(Color onSurface) {
    final base = GoogleFonts.interTextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.0,
        color: onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: onSurface,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        color: onSurface,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        color: onSurface.withOpacity(0.75),
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: onSurface,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
        color: onSurface.withOpacity(0.6),
      ),
    );
  }

  // --- Themes -------------------------------------------------------------
  static ThemeData dark() {
    final colors = ColorScheme.dark(
      primary: pulse,
      onPrimary: ink900,
      secondary: glow,
      surface: ink800,
      onSurface: ink100,
      error: danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: ink900,
      textTheme: _textTheme(ink100),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ink100,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pulse,
          foregroundColor: ink900,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: ink700.withOpacity(0.6),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  static ThemeData light() {
    final colors = ColorScheme.light(
      primary: ink800,
      onPrimary: Colors.white,
      secondary: glow,
      surface: Colors.white,
      onSurface: ink900,
      error: danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: ink50,
      textTheme: _textTheme(ink900),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ink900,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink900,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: ink900.withOpacity(0.06)),
        ),
      ),
    );
  }
}
