import 'package:flutter/material.dart';

/// Responsive sizing and breakpoint helper based on a 390x844 mobile baseline.
class AppResponsive {
  AppResponsive._(this.context) : _size = MediaQuery.sizeOf(context);

  factory AppResponsive.of(BuildContext context) => AppResponsive._(context);

  final BuildContext context;
  final Size _size;

  static const double _designWidth = 390.0;
  static const double _designHeight = 844.0;

  double get width => _size.width;
  double get height => _size.height;

  bool get isCompact => width < 360;
  bool get isTablet => width >= 600;
  bool get isLandscape => width > height;

  /// Computes a safe device-based text scale factor used globally in GetMaterialApp.builder.
  static double deviceTextScaleForWidth(double width) {
    if (width >= 600) return 1.10;
    return (width / _designWidth).clamp(0.88, 1.08);
  }

  /// Clamped horizontal scale factor so UI stays balanced on small & large screens.
  double get widthScale => (width / _designWidth).clamp(0.84, 1.25);

  /// Clamped vertical scale factor.
  double get heightScale => (height / _designHeight).clamp(0.80, 1.22);

  /// Scales width-based dimensions (paddings, icon badges, radii).
  double w(double value) => value * widthScale;

  /// Scales height-based dimensions (vertical gaps, heights).
  double h(double value) => value * heightScale;

  /// Base font size; global text scaling is applied automatically via GetMaterialApp.builder.
  double sp(double value) => value;

  /// Constrains centered form/card layouts on tablets and desktop windows.
  double get maxContentWidth => isTablet ? 480.0 : 440.0;

  /// Standard horizontal page padding adapted to screen width.
  double get horizontalPadding => isTablet ? 32.0 : (isCompact ? 18.0 : 24.0);
}
