import 'package:flutter/material.dart';

/// Mangaung Metro brand palette, sampled from the municipal logo.
class AppColors {
  // Brand
  static const Color primary = Color(0xFFF26F21); // Mangaung orange, deepened for contrast
  static const Color primaryDark = Color(0xFFD35A12);
  static const Color primaryLight = Color(0xFFF89235); // Logo orange
  static const Color primarySoft = Color(0xFFFFF1E5);
  static const Color lime = Color(0xFFCFD534); // Logo green
  static const Color limeDark = Color(0xFF6F7D0B);
  static const Color limeSoft = Color(0xFFF6F8DC);
  static const Color charcoal = Color(0xFF1C1B1A); // Logo black

  static const Color secondary = limeDark;
  static const Color accent = Color(0xFFD93025);

  // Surfaces and text
  static const Color background = Color(0xFFF8F6F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = charcoal;
  static const Color textSecondary = Color(0xFF6B6966);
  static const Color textMuted = Color(0xFFA2A3A3);
  static const Color divider = Color(0xFFECE8E3);

  // Status colors
  static const Color success = Color(0xFF5B8C1A);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFD93025);
  static const Color info = Color(0xFF2F80ED);

  // Aliases for screens that still use the old orange names
  static const Color primaryOrange = primary;
  static const Color secondaryOrange = primaryLight;
  static const Color lightOrange = Color(0xFFFFB27A);
}
