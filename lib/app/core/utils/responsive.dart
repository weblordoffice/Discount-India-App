// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Global responsive sizing, breakpoint, and layout helpers.
class Responsive {
  Responsive._();

  static const Size designSize = Size(390, 844);
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  /// Responsive text size clamped to stay legible on small phones and tablets.
  static double sp(double size) {
    final scaled = size.sp;
    return scaled.clamp(size * 0.88, size * 1.22);
  }

  /// Responsive width clamped so spacings do not over-expand on wide screens.
  static double w(double size) {
    final scaled = size.w;
    return scaled.clamp(size * 0.85, size * 1.35);
  }

  /// Responsive height clamped for consistent vertical rhythm.
  static double h(double size) {
    final scaled = size.h;
    return scaled.clamp(size * 0.85, size * 1.3);
  }

  /// Responsive border radius.
  static double r(double radius) {
    final scaled = radius.r;
    return scaled.clamp(radius * 0.85, radius * 1.25);
  }

  /// Adaptive horizontal screen padding based on viewport width.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint) return 32;
    if (width >= mobileBreakpoint) return 24;
    if (width < 350) return 12;
    return 16;
  }

  /// Adaptive grid column count for dashboard/module cards.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint) return 4;
    if (width >= mobileBreakpoint) return 3;
    return 2;
  }

  /// Adaptive card aspect ratio to prevent text overflow on narrow phones.
  static double gridAspectRatio(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint) return 1.55;
    if (width >= mobileBreakpoint) return 1.45;
    if (width < 360) return 1.25;
    return 1.38;
  }
}

/// Centers content with a comfortable max width on tablet/desktop viewports.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1040,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),
          child: child,
        ),
      ),
    );
  }
}
