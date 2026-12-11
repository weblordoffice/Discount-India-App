import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_responsive.dart';
import 'splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is instantiated when view is mounted.
    controller;
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0E45D4),
                Color(0xFF0A33A8),
                Color(0xFF06206E),
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Ambient top radial glow
              Positioned(
                top: -r.h(90),
                left: -60,
                right: -60,
                child: Container(
                  height: r.h(360),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom layered translucent waves
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: r.h(190),
                child: const CustomPaint(painter: _BottomWavesPainter()),
              ),

              // Main centered content
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: r.h(20),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                      child: _AnimatedSplashContent(responsive: r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSplashContent extends StatefulWidget {
  const _AnimatedSplashContent({required this.responsive});

  final AppResponsive responsive;

  @override
  State<_AnimatedSplashContent> createState() => _AnimatedSplashContentState();
}

class _AnimatedSplashContentState extends State<_AnimatedSplashContent>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _spinController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _fadeAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    _scaleAnim = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.responsive;
    final logoScale = r.isCompact ? 0.88 : (r.isTablet ? 1.15 : 1.0);

    return FadeTransition(
      opacity: _fadeAnim,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: r.h(16)),
          ScaleTransition(
            scale: _scaleAnim,
            child: Transform.scale(
              scale: logoScale,
              child: const _DiscountCartLogo(),
            ),
          ),
          SizedBox(height: r.h(28)),
          Text(
            'Discount App',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.sp(34),
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.6,
              height: 1.15,
            ),
          ),
          SizedBox(height: r.h(12)),
          Text(
            'Compare Prices. Shop Smart.\nEarn Instant 5% Cashback.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.sp(15.5),
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.86),
              height: 1.48,
              letterSpacing: 0.1,
            ),
          ),
          SizedBox(height: r.h(56)),
          RotationTransition(
            turns: _spinController,
            child: SizedBox(
              width: r.w(38),
              height: r.w(38),
              child: const CustomPaint(painter: _GradientRingPainter()),
            ),
          ),
          SizedBox(height: r.h(16)),
          Text(
            'Loading your savings...',
            style: TextStyle(
              fontSize: r.sp(13.5),
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.80),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom vector shopping cart with floating tilted orange '%' tag badge.
class _DiscountCartLogo extends StatelessWidget {
  const _DiscountCartLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 118,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft glow behind the cart
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const CustomPaint(
            size: Size(138, 108),
            painter: _CartIllustrationPainter(),
          ),
          // Floating tilted orange '%' diamond badge
          Positioned(
            right: 6,
            top: 24,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFB020), AppColors.accentOrangeDark],
                  ),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Transform.rotate(
                  angle: -math.pi / 4,
                  child: const Center(
                    child: Text(
                      '%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartIllustrationPainter extends CustomPainter {
  const _CartIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final subtleFill = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    // Cart basket path
    final basket = Path()
      ..moveTo(size.width * 0.18, size.height * 0.25)
      ..lineTo(size.width * 0.80, size.height * 0.25)
      ..lineTo(size.width * 0.72, size.height * 0.62)
      ..lineTo(size.width * 0.28, size.height * 0.62)
      ..close();

    canvas.drawPath(basket, subtleFill);
    canvas.drawPath(basket, strokePaint);

    // Handle & frame
    final handle = Path()
      ..moveTo(size.width * 0.04, size.height * 0.15)
      ..lineTo(size.width * 0.15, size.height * 0.15)
      ..lineTo(size.width * 0.28, size.height * 0.62)
      ..lineTo(size.width * 0.25, size.height * 0.73)
      ..lineTo(size.width * 0.73, size.height * 0.73);
    canvas.drawPath(handle, strokePaint);

    // Inner grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.43),
      Offset(size.width * 0.75, size.height * 0.43),
      gridPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.40, size.height * 0.25),
      Offset(size.width * 0.42, size.height * 0.62),
      gridPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.58, size.height * 0.25),
      Offset(size.width * 0.56, size.height * 0.62),
      gridPaint,
    );

    // Wheels
    final wheelCenter1 = Offset(size.width * 0.34, size.height * 0.87);
    final wheelCenter2 = Offset(size.width * 0.65, size.height * 0.87);
    canvas.drawCircle(wheelCenter1, 7.5, strokePaint);
    canvas.drawCircle(wheelCenter2, 7.5, strokePaint);
    canvas.drawCircle(wheelCenter1, 2.2, Paint()..color = Colors.white);
    canvas.drawCircle(wheelCenter2, 2.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GradientRingPainter extends CustomPainter {
  const _GradientRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          Colors.white.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.95),
        ],
      ).createShader(rect);

    canvas.drawArc(rect.deflate(2), 0, math.pi * 1.65, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomWavesPainter extends CustomPainter {
  const _BottomWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wave1 = Path()
      ..moveTo(0, size.height * 0.52)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.18,
        size.width * 0.62,
        size.height * 0.78,
        size.width,
        size.height * 0.34,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave1,
      Paint()..color = const Color(0xFF2B67F6).withValues(alpha: 0.26),
    );

    final wave2 = Path()
      ..moveTo(0, size.height * 0.70)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.92,
        size.width * 0.70,
        size.height * 0.38,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave2,
      Paint()..color = const Color(0xFF4F8BFF).withValues(alpha: 0.20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
