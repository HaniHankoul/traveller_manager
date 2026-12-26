import 'package:flutter/rendering.dart';

class AppColors {
  AppColors._();

  // Primary Dark Blue & Crisp White Palette
  static const Color deepNavy = Color(0xFF0B2749);
  static const Color royalBlue = Color(0xFF0B397C);
  static const Color cobalt = Color(0xFF0B59CB);
  static const Color skyAccent = Color(0xFF1C6DDC);
  static const Color iceBlue = Color(0xFFD7ECFF);
  static const Color mistBlue = Color(0xFFE3EFFE);
  static const Color softWhite = Color(0xFFF6FBFF);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Text Colors (AeroLink iPhone tokens)
  static const Color textPrimary = Color(0xFF0B2749);
  static const Color textSecondary = Color(0xFF466180);
  static const Color textMuted = Color(0xFF6B84A0);

  // Semantic Status Colors
  static const Color success = Color(0xFF086743);
  static const Color successBg = Color(0xFFDBF6E9);
  static const Color warning = Color(0xFF88460C);
  static const Color warningBg = Color(0xFFFFEED4);
  static const Color danger = Color(0xFFAD2E42);
  static const Color dangerBg = Color(0xFFFFE4E6);
  static const Color info = Color(0xFF094FA9);
  static const Color infoBg = Color(0xFFDCECFF);

  // Hairline divider
  static const Color hairline = Color(0x1E3068A3);

  // Background Gradient (AeroLink Sky)
  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD7ECFF),
      Color(0xFFF6FBFF),
      Color(0xFFE3EFFE),
      Color(0xFFC9E1FF),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
  );

  // Dark Blue Accent Gradient
  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C6DDC), Color(0xFF0646A1)],
  );

  // Primary Action Button Gradient
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1C6DDC), Color(0xFF0646A1)],
  );
}

extension ColorOpacityCompat on Color {
  /// Version-safe alpha helper avoiding Flutter 3.27+ withOpacity deprecation.
  Color op(double opacity) {
    final clamped = opacity.clamp(0.0, 1.0);
    return withAlpha((clamped * 255).round());
  }
}
