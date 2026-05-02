import 'package:flutter/material.dart';

class AppColors {
  // Primary colors - RED theme
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryDark = Color(0xFFB71C1C);
  static const Color primaryLight = Color(0xFFEF5350);
  static const Color primaryVariant = Color(0xFFFF1744);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Secondary / Accent
  static const Color secondary = Color(0xFF263238);
  static const Color secondaryLight = Color(0xFF37474F);
  static const Color secondaryDark = Color(0xFF1A2327);

  // Magnitude colors
  static const Color magnitudeLow = Color(0xFF66BB6A);
  static const Color magnitudeMedium = Color(0xFFFFCA28);
  static const Color magnitudeHigh = Color(0xFFFF7043);
  static const Color magnitudeCritical = Color(0xFFEF5350);

  // Risk level colors
  static const Color riskLow = Color(0xFF66BB6A);
  static const Color riskMedium = Color(0xFFFFCA28);
  static const Color riskHigh = Color(0xFFFF7043);
  static const Color riskCritical = Color(0xFFEF5350);

  // UI colors
  static const Color background = Color(0xFFF8F9FA);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2C2C2C);
  static const Color error = Color(0xFFEF5350);
  static const Color success = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFFFCA28);
  static const Color info = Color(0xFF42A5F5);

  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textOnDark = Color(0xFFE0E0E0);
  static const Color textOnDarkSecondary = Color(0xFFAAAAAA);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD32F2F), Color(0xFFFF5252)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Get magnitude color
  static Color getMagnitudeColor(double magnitude) {
    if (magnitude < 3.0) return magnitudeLow;
    if (magnitude < 5.0) return magnitudeMedium;
    if (magnitude < 7.0) return magnitudeHigh;
    return magnitudeCritical;
  }

  // Get risk level color
  static Color getRiskLevelColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return riskLow;
      case 'medium':
        return riskMedium;
      case 'high':
        return riskHigh;
      case 'critical':
        return riskCritical;
      default:
        return riskMedium;
    }
  }
}
