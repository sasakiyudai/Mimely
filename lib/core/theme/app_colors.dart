import 'package:flutter/material.dart';

/// Monochrome Color Palette
/// Sophisticated black, white, and gray tones
class AppColors {
  // ============================================================
  // Light Theme Colors
  // ============================================================

  // Primary (Black)
  static const Color primary = Color(0xFF000000);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Secondary (Dark Gray)
  static const Color secondary = Color(0xFF2C2C2C);
  static const Color onSecondary = Color(0xFFFFFFFF);

  // Background & Surface
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF000000);

  // Text
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);

  // Borders & Dividers
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  // Input
  static const Color inputBackground = Color(0xFFF5F5F5);

  // States
  static const Color error = Color(0xFF1A1A1A); // Dark for error (monochrome approach)
  static const Color onError = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF2C2C2C);
  static const Color warning = Color(0xFF666666);

  // Overlay
  static const Color overlay = Color(0x80000000);

  // ============================================================
  // Dark Theme Colors
  // ============================================================

  // Primary (White)
  static const Color primaryDark = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF000000);

  // Secondary (Light Gray)
  static const Color secondaryDark = Color(0xFFE0E0E0);
  static const Color onSecondaryDark = Color(0xFF000000);

  // Background & Surface
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color onSurfaceDark = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB3B3B3);
  static const Color textTertiaryDark = Color(0xFF808080);

  // Borders & Dividers
  static const Color borderDark = Color(0xFF333333);
  static const Color dividerDark = Color(0xFF2C2C2C);

  // Input
  static const Color inputBackgroundDark = Color(0xFF0D0D0D);

  // States
  static const Color errorDark = Color(0xFFFFFFFF);
  static const Color onErrorDark = Color(0xFF000000);
  static const Color successDark = Color(0xFFE0E0E0);
  static const Color warningDark = Color(0xFFB3B3B3);

  // Overlay
  static const Color overlayDark = Color(0x80FFFFFF);

  // ============================================================
  // Gradients
  // ============================================================

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF000000), Color(0xFF2C2C2C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
