import 'package:flutter/material.dart';

/// Centralized color palette for the Discount App.
abstract final class AppColors {
  // Brand & Primary
  static const Color primary = Color(0xFF1046D6);
  static const Color primaryDark = Color(0xFF072473);
  static const Color primaryLight = Color(0xFF2B67F6);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color accentOrangeDark = Color(0xFFF57C00);

  // Backgrounds & Surfaces
  static const Color scaffoldBg = Color(0xFFF8FAFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5FB);
  static const Color primarySoft = Color(0xFFEFF5FF);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color errorSoft = Color(0xFFFEE2E2);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFE5EAF2);

  // Role Cards
  static const Color customerCardStart = Color(0xFFEEF4FF);
  static const Color customerCardEnd = Color(0xFFE0ECFF);
  static const Color customerBorder = Color(0xFF6FA0FF);

  static const Color merchantCardStart = Color(0xFFEAFAEE);
  static const Color merchantCardEnd = Color(0xFFD9F5E1);
  static const Color merchantBorder = Color(0xFF72D18D);
  static const Color merchantGreen = Color(0xFF15803D);

  // Semantic / Snackbar
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF2563EB);
}
