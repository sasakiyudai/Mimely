import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography System
/// Rounded, bold, pop-style - Emphasizing fun and approachability
class AppTextStyles {
  // Font family - Using system rounded fonts for playful feel
  static const String fontFamily = 'SF Pro Rounded'; // iOS rounded
  static const String fontFamilyAndroid = 'Roboto'; // Android default

  // ============================================================
  // Headings - Bold and Playful
  // ============================================================

  static const TextStyle h1 = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800, // Extra Bold
    height: 1.2,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700, // Bold
    height: 1.3,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.4,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  // ============================================================
  // Body Text - Clear and Friendly
  // ============================================================

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600, // Semibold for emphasis
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // ============================================================
  // Captions & Labels
  // ============================================================

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700, // Bold for labels
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textSecondary,
  );

  // ============================================================
  // Buttons - Bold and Inviting
  // ============================================================

  static const TextStyle button = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700, // Bold
    height: 1.2,
    letterSpacing: 0.2,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.1,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800, // Extra Bold
    height: 1.2,
    letterSpacing: 0.3,
  );

  // ============================================================
  // Special - Numbers and Stats
  // ============================================================

  static const TextStyle number = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );

  static const TextStyle numberLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.1,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );

  static const TextStyle numberSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
    color: AppColors.textSecondary,
  );

  // ============================================================
  // App-Specific Styles
  // ============================================================

  // Title on orange background
  static const TextStyle titleOnOrange = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: AppColors.textOnOrange,
  );

  // Hashtag style
  static const TextStyle hashtag = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.primary,
  );

  // Username style
  static const TextStyle username = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.textPrimary,
  );
}
