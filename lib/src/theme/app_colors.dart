import 'package:flutter/material.dart';

class AppColors {
  static const Color orange = Color(0xFFFF6600);

  // Dark
  static const Color bgDark = Color(0xFF0D1117);
  static const Color surfaceDark = Color(0xFF161B22);
  static const Color borderDark = Color(0xFF30363D);
  static const Color textPrimaryDark = Color(0xFFF0F6FC);
  static const Color textMutedDark = Color(0xFF8B949E);
  static const Color linkDark = Color(0xFF58A6FF);

  // Light
  static const Color bgLight = Color(0xFFF6F8FA);
  static const Color surfaceLight = Colors.white;
  static const Color borderLight = Color(0xFFD0D7DE);
  static const Color textPrimaryLight = Color(0xFF1F2328);
  static const Color textMutedLight = Color(0xFF57606A);
  static const Color linkLight = Color(0xFF1F6FEB);

  static Color textPrimary(bool isDark) =>
      isDark ? textPrimaryDark : textPrimaryLight;
  static Color textMuted(bool isDark) =>
      isDark ? textMutedDark : textMutedLight;
  static Color border(bool isDark) => isDark ? borderDark : borderLight;
  static Color surface(bool isDark) => isDark ? surfaceDark : surfaceLight;
  static Color bg(bool isDark) => isDark ? bgDark : bgLight;
  static Color link(bool isDark) => isDark ? linkDark : linkLight;
}
