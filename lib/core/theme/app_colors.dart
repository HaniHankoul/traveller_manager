import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Dark Blue & Crisp White Palette
  static const Color deepNavy = Color(0xFF0A2540);
  static const Color royalBlue = Color(0xFF123E6D);
  static const Color cobalt = Color(0xFF1D5FA7);
  static const Color skyAccent = Color(0xFF3B9EFF);
  static const Color iceBlue = Color(0xFFD6ECFF);
  static const Color mistBlue = Color(0xFFEBF6FF);
  static const Color softWhite = Color(0xFFF7FBFF);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF0A2540);
  static const Color textSecondary = Color(0xFF476382);
  static const Color textMuted = Color(0xFF7B93AD);

  // Semantic Status Colors
  static const Color success = Color(0xFF0E9F6E);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Background Gradient
  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE4F2FF),
      Color(0xFFF3F9FF),
      Color(0xFFD3E9FF),
      Color(0xFFEAF5FF),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
  );

  // Dark Blue Accent Gradient
  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A2540),
      Color(0xFF164A82),
    ],
  );
}

extension ColorOpacityCompat on Color {
  /// Version-safe alpha helper avoiding Flutter 3.27+ withOpacity deprecation.
  Color op(double opacity) {
    final clamped = opacity.clamp(0.0, 1.0);
    return withAlpha((clamped * 255).round());
  }
}
