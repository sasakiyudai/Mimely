import 'package:flutter/material.dart';

/// Passion Orange Color Palette
/// Playful, colorful, and energetic - Pinterest × TikTok × Snapchat vibes
class AppColors {
  // ============================================================
  // Brand Colors
  // ============================================================

  // Passion Orange - Primary Brand Color
  static const Color passionOrange = Color(0xFFFF7A00);
  static const Color primary = passionOrange;
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Secondary Colors - Playful accents
  static const Color softPink = Color(0xFFFFB6C1);
  static const Color softYellow = Color(0xFFFFE38D);
  static const Color lightOrange = Color(0xFFFFB380);
  static const Color peach = Color(0xFFFFDAB9);

  // ============================================================
  // Light Theme Colors
  // ============================================================

  // Background & Surface
  static const Color background = Color(0xFFFFFBF5); // Warm white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFFF8F0); // Slight orange tint
  static const Color onSurface = Color(0xFF2D2D2D);

  // Text
  static const Color textPrimary = Color(0xFF2D2D2D);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  static const Color textOnOrange = Color(0xFFFFFFFF);

  // Borders & Dividers
  static const Color border = Color(0xFFFFE5CC); // Light orange border
  static const Color divider = Color(0xFFFFF0E0);

  // Input
  static const Color inputBackground = Color(0xFFFFF8F0);
  static const Color inputBorder = Color(0xFFFFD9B3);

  // States
  static const Color error = Color(0xFFFF3B30);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);

  // Social Actions
  static const Color like = Color(0xFFFF3B30); // Red heart
  static const Color comment = Color(0xFF007AFF); // Blue
  static const Color share = Color(0xFF34C759); // Green

  // Overlay
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);

  // ============================================================
  // Dark Theme Colors
  // ============================================================

  // Primary (Passion Orange stays the same)
  static const Color primaryDark = passionOrange;
  static const Color onPrimaryDark = Color(0xFFFFFFFF);

  // Background & Surface
  static const Color backgroundDark = Color(0xFF1A1A1A);
  static const Color surfaceDark = Color(0xFF2D2D2D);
  static const Color surfaceVariantDark = Color(0xFF3A3A3A);
  static const Color onSurfaceDark = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB3B3B3);
  static const Color textTertiaryDark = Color(0xFF808080);

  // Borders & Dividers
  static const Color borderDark = Color(0xFF4A4A4A);
  static const Color dividerDark = Color(0xFF3A3A3A);

  // Input
  static const Color inputBackgroundDark = Color(0xFF262626);
  static const Color inputBorderDark = Color(0xFF4A4A4A);

  // States
  static const Color errorDark = Color(0xFFFF453A);
  static const Color onErrorDark = Color(0xFFFFFFFF);
  static const Color successDark = Color(0xFF32D74B);
  static const Color warningDark = Color(0xFFFFD60A);

  // Overlay
  static const Color overlayDark = Color(0x80000000);
  static const Color overlayLightDark = Color(0x40000000);

  // ============================================================
  // Gradients - Playful and Colorful
  // ============================================================

  // Orange to Pink gradient - Primary
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF7A00), Color(0xFFFFB6C1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Orange to Yellow gradient - Warm and energetic
  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFFF7A00), Color(0xFFFFE38D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Soft Pink to Yellow - Dreamy
  static const LinearGradient dreamyGradient = LinearGradient(
    colors: [Color(0xFFFFB6C1), Color(0xFFFFE38D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light surface gradient
  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFFFFF8F0), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Modify mode gradient - Subtle orange emphasis
  static const LinearGradient modifyGradient = LinearGradient(
    colors: [Color(0xFFFFF0E0), Color(0xFFFFE5CC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Dark surface gradient
  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ============================================================
  // Shadow Colors - Soft and Friendly
  // ============================================================

  static const Color shadow = Color(0x1AFF7A00); // Soft orange shadow
  static const Color shadowDark = Color(0x40000000);
}
