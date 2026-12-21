import 'package:flutter/material.dart';

/// الهوية البصرية لملفوف: أورنج / أسود / أبيض + أحمر فقط للأيام المكتملة والمرفوضة والإلغاء
class AppColors {
  const AppColors._();

  // Brand Orange
  static const Color orange = Color(0xFFFF6B00);
  static const Color orangePressed = Color(0xFFE65F00);
  static const Color orangeSoft = Color(0xFFFFF2E6);
  static const Color orangeLightBg = Color(0xFFFFF8F2);
  static const Color orangeBorder = Color(0xFFFFCAA3);
  static const Color orangeDarkInk = Color(0xFFB84A00);

  // Black & Dark Surfaces
  static const Color black = Color(0xFF0B0B0C);
  static const Color blackSecondary = Color(0xFF18181B);
  static const Color blackBorder = Color(0xFF2A2A31);

  // White & Neutral Canvas
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF6F6F7);
  static const Color border = Color(0xFFE4E4E7);
  static const Color mutedSurface = Color(0xFFECECEF);
  static const Color textPrimary = Color(0xFF0B0B0C);
  static const Color textSecondary = Color(0xFF62626B);
  static const Color textMuted = Color(0xFF8E8E97);

  // Red (ONLY for full/unavailable 2/2 days, rejected advances, and cancel/destructive actions)
  static const Color redSoft = Color(0xFFFEE2E2);
  static const Color redBorder = Color(0xFFF87171);
  static const Color redSolid = Color(0xFFDC2626);
  static const Color redText = Color(0xFF991B1B);
}
