import 'package:flutter/material.dart';

class AppColors {
  // Brand & Primary
  static const Color primary = Color(0xFFB74134); // Terracotta
  static const Color primaryDark = Color(0xFF8F2D23);
  static const Color primaryLight = Color(0xFFFBEBE8);
  static const Color primaryOnDark = Color(0xFFF07167); // High-contrast coral on dark slate

  // Status & Categories
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFE8F8F0);
  static const Color successOnDark = Color(0xFF4ADE80);

  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningOnDark = Color(0xFFFBBF24);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);
  static const Color dangerOnDark = Color(0xFFF87171);

  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFEFF6FF);
  static const Color infoOnDark = Color(0xFF60A5FA);

  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoLight = Color(0xFFEEF2FF);
  static const Color indigoOnDark = Color(0xFF818CF8);

  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFF3E8FF);
  static const Color purpleOnDark = Color(0xFFC4B5FD);

  static const Color teal = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFFE6FFFA);
  static const Color tealOnDark = Color(0xFF2DD4BF);

  // Event Types
  static const Color exam = Color(0xFFC0392B);
  static const Color examLight = Color(0xFFFADBD8);
  static const Color assignment = Color(0xFF16A34A);
  static const Color assignmentLight = Color(0xFFD4EFDF);
  static const Color activity = Color(0xFF2563EB);
  static const Color activityLight = Color(0xFFD4E6F1);

  static Color primaryAdaptive(bool isDark) =>
      isDark ? primaryOnDark : primary;
  static Color successAdaptive(bool isDark) =>
      isDark ? successOnDark : success;
  static Color warningAdaptive(bool isDark) =>
      isDark ? warningOnDark : warning;
  static Color dangerAdaptive(bool isDark) =>
      isDark ? dangerOnDark : danger;
  static Color infoAdaptive(bool isDark) =>
      isDark ? infoOnDark : info;
  static Color tealAdaptive(bool isDark) =>
      isDark ? tealOnDark : teal;
}
