// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/responsive.dart';

/// Global responsive typography built with Plus Jakarta Sans.
class AppTypography {
  AppTypography._();

  static String? get fontFamily => GoogleFonts.plusJakartaSans().fontFamily;

  static TextStyle _jakarta(
    TextStyle? base, {
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      textStyle: base,
      fontSize: Responsive.sp(size),
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme buildTextTheme(TextTheme base, ColorScheme colorScheme) {
    return base
        .copyWith(
          displayLarge: _jakarta(
            base.displayLarge,
            size: 36,
            weight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.15,
          ),
          displayMedium: _jakarta(
            base.displayMedium,
            size: 30,
            weight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.18,
          ),
          displaySmall: _jakarta(
            base.displaySmall,
            size: 26,
            weight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.2,
          ),
          headlineLarge: _jakarta(
            base.headlineLarge,
            size: 24,
            weight: FontWeight.w700,
            letterSpacing: -0.25,
            height: 1.24,
          ),
          headlineMedium: _jakarta(
            base.headlineMedium,
            size: 22,
            weight: FontWeight.w700,
            letterSpacing: -0.2,
            height: 1.26,
          ),
          headlineSmall: _jakarta(
            base.headlineSmall,
            size: 20,
            weight: FontWeight.w700,
            letterSpacing: -0.15,
            height: 1.28,
          ),
          titleLarge: _jakarta(
            base.titleLarge,
            size: 18,
            weight: FontWeight.w700,
            height: 1.3,
          ),
          titleMedium: _jakarta(
            base.titleMedium,
            size: 16,
            weight: FontWeight.w600,
            height: 1.32,
          ),
          titleSmall: _jakarta(
            base.titleSmall,
            size: 14,
            weight: FontWeight.w600,
            height: 1.32,
          ),
          bodyLarge: _jakarta(
            base.bodyLarge,
            size: 15,
            weight: FontWeight.w400,
            height: 1.45,
          ),
          bodyMedium: _jakarta(
            base.bodyMedium,
            size: 14,
            weight: FontWeight.w400,
            height: 1.45,
          ),
          bodySmall: _jakarta(
            base.bodySmall,
            size: 12,
            weight: FontWeight.w400,
            height: 1.4,
          ),
          labelLarge: _jakarta(
            base.labelLarge,
            size: 14,
            weight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
          labelMedium: _jakarta(
            base.labelMedium,
            size: 12,
            weight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          labelSmall: _jakarta(
            base.labelSmall,
            size: 11,
            weight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        )
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );
  }
}
