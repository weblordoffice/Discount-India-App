import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import 'splash_controller.dart';

class SplashView extends StatefulWidget {
  final Widget? nextScreen;
  final String nextRoute;
  final Duration splashDuration;

  const SplashView({
    super.key,
    this.nextScreen,
    this.nextRoute = AppRoutes.chooseRole,
    this.splashDuration = const Duration(milliseconds: 3600),
  });

  @override
  State<SplashView> createState() =>
      _DiscountIndianSplashScreenState();
}

class _DiscountIndianSplashScreenState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _loopController;
  late final AnimationController _loaderController;

  late final Animation<Offset> _topWaveSlide;
  late final Animation<double> _cloudsFade;
  late final Animation<double> _bagScale;
  late final Animation<double> _bagFade;
  late final Animation<double> _discountFade;
  late final Animation<Offset> _discountSlide;
  late final Animation<double> _indianScale;
  late final Animation<double> _indianFade;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<Offset> _skylineSlide;
  late final Animation<double> _skylineFade;
  late final Animation<double> _loaderFade;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    )..repeat();

    _topWaveSlide = Tween<Offset>(
      begin: const Offset(-0.45, -0.45),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.34, curve: Curves.easeOutCubic),
    ));

    _cloudsFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.05, 0.45, curve: Curves.easeOut),
    ));

    _bagScale = Tween<double>(begin: 0.25, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.14, 0.54, curve: Curves.easeOutBack),
    ));

    _bagFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.14, 0.38, curve: Curves.easeIn),
    ));

    _discountSlide = Tween<Offset>(
      begin: const Offset(0, 0.45),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.38, 0.66, curve: Curves.easeOutBack),
    ));

    _discountFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.38, 0.58, curve: Curves.easeIn),
    ));

    _indianScale = Tween<double>(begin: 0.45, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.48, 0.76, curve: Curves.easeOutBack),
    ));

    _indianFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.48, 0.66, curve: Curves.easeIn),
    ));

    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.66, 0.86, curve: Curves.easeIn),
    ));

    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.66, 0.88, curve: Curves.easeOutCubic),
    ));

    _skylineSlide = Tween<Offset>(
      begin: const Offset(0, 0.45),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.42, 0.88, curve: Curves.easeOutCubic),
    ));

    _skylineFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.42, 0.75, curve: Curves.easeIn),
    ));

    _loaderFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.76, 1.0, curve: Curves.easeIn),
    ));

    _entryController.forward();

    Future.delayed(widget.splashDuration, () {
      if (!mounted) return;
      if (widget.nextScreen != null) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, _, _) => widget.nextScreen!,
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      } else {
        final targetRoute =
            widget.nextRoute == AppRoutes.chooseRole &&
                    Get.isRegistered<SplashController>()
                ? Get.find<SplashController>().resolvedNextRoute.value
                : widget.nextRoute;
        Get.offAllNamed(targetRoute);
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _loopController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF9),
      body: Stack(
        children: [
          // 1. Warm Radial Glow Background
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.0, -0.18),
                  radius: 1.05,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFFFF8F0),
                    Color(0xFFFFF0E2),
                  ],
                  stops: [0.0, 0.58, 1.0],
                ),
              ),
            ),
          ),

          // 2. Soft Peach Background Clouds
          Positioned.fill(
            child: FadeTransition(
              opacity: _cloudsFade,
              child: CustomPaint(
                painter: _SoftCloudsPainter(),
              ),
            ),
          ),

          // 3. Top-Left Tricolor Flowing Wave
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _topWaveSlide,
              child: CustomPaint(
                size: Size(size.width, 175),
                painter: _TopTricolorWavePainter(),
              ),
            ),
          ),

          // 4. Bottom Indian Monuments Skyline + Bottom Tricolor Wave
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _skylineFade,
              child: SlideTransition(
                position: _skylineSlide,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: Size(size.width, 148),
                      painter: _DetailedIndiaSkylinePainter(),
                    ),
                    CustomPaint(
                      size: Size(size.width, 102),
                      painter: _BottomTricolorWavePainter(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. Center Hero Section (Bag, Title, Badge, Tagline)
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 78, left: 16, right: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Animated Shopping Bag + Price Tag + Sparkles + Swoosh
                    FadeTransition(
                      opacity: _bagFade,
                      child: ScaleTransition(
                        scale: _bagScale,
                        child: AnimatedBuilder(
                          animation: _loopController,
                          builder: (context, _) {
                            final t = _loopController.value * 2 * math.pi;
                            final floatY = math.sin(t) * 5.0;
                            final tagAngle = math.sin(t) * 0.085;
                            final sparkleScale =
                                0.72 + (math.sin(t * 2) * 0.28);

                            return Transform.translate(
                              offset: Offset(0, floatY),
                              child: SizedBox(
                                width: 270,
                                height: 192,
                                child: CustomPaint(
                                  painter: _DetailedShoppingBagPainter(
                                    tagSwingAngle: tagAngle,
                                    sparkleScale: sparkleScale,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 2),

                    // "Discount" with Spinning 24-Spoke Ashoka Chakra 'O'
                    FadeTransition(
                      opacity: _discountFade,
                      child: SlideTransition(
                        position: _discountSlide,
                        child: _buildDiscountTitle(),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // "Indian" Red Skewed Pill Badge with Dual Speed Lines
                    FadeTransition(
                      opacity: _indianFade,
                      child: ScaleTransition(
                        scale: _indianScale,
                        child: _buildIndianBadge(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tagline: "Shop More • Save More" + Orange Swoosh
                    FadeTransition(
                      opacity: _taglineFade,
                      child: SlideTransition(
                        position: _taglineSlide,
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Shop More',
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0A2240),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: CircleAvatar(
                                    radius: 3.6,
                                    backgroundColor: Color(0xFFFF8C00),
                                  ),
                                ),
                                Text(
                                  'Save More',
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0A2240),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomPaint(
                              size: const Size(155, 16),
                              painter: _TaglineSwooshPainter(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ),
          ),

          // 6. Bottom 10-Dot Rotating Red Loader + "Loading..."
          Positioned(
            bottom: 22,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _loaderFade,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _loaderController,
                    builder: (_, _) => CustomPaint(
                      size: const Size(34, 34),
                      painter: _DotSpinnerPainter(
                        progress: _loaderController.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Loading...',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0A2240),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountTitle() {
    final textStyle = GoogleFonts.poppins(
      fontSize: 44,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: const Color(0xFF0A2240),
      height: 1.0,
      letterSpacing: -1.4,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Disc', style: textStyle),
        Padding(
          padding: const EdgeInsets.only(left: 1, right: 3, top: 2),
          child: AnimatedBuilder(
            animation: _loopController,
            builder: (_, _) => CustomPaint(
              size: const Size(37, 37),
              painter: _TricolorOPainter(
                chakraAngle: _loopController.value * 2 * math.pi,
              ),
            ),
          ),
        ),
        Text('unt', style: textStyle),
        Transform.translate(
          offset: const Offset(3, -17),
          child: CustomPaint(
            size: const Size(24, 26),
            painter: _AccentRaysPainter(),
          ),
        ),
      ],
    );
  }

  Widget _buildIndianBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _speedLine(36),
            const SizedBox(height: 6),
            _speedLine(22),
          ],
        ),
        const SizedBox(width: 9),
        Transform(
          transform: Matrix4.skewX(-0.15),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF1E1E), Color(0xFFD50000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x45D50000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              'India',
              style: GoogleFonts.poppins(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.12,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _speedLine(36),
            const SizedBox(height: 6),
            _speedLine(22),
          ],
        ),
      ],
    );
  }

  Widget _speedLine(double width) {
    return Container(
      width: width,
      height: 4.5,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF3B3B), Color(0xFFD50000)],
        ),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

// ============================================================================
// CUSTOM PAINTERS (100% DETAILED)
// ============================================================================

class _SoftCloudsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = const Color(0xFFFFE9D6).withValues(alpha: 0.55);

    // Top-Left Cloud Cluster
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.21), 58, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.24), 42, cloudPaint);
    canvas.drawCircle(Offset(0, size.height * 0.26), 46, cloudPaint);

    // Top-Right Cloud Cluster
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.13), 62, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.82, size.height * 0.18), 44, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.20), 30, cloudPaint);

    // Lower-Left & Lower-Right Soft Clouds behind Skyline
    final lowerCloudPaint = Paint()
      ..color = const Color(0xFFFFE4CE).withValues(alpha: 0.48);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.67), 56, lowerCloudPaint);
    canvas.drawCircle(Offset(size.width * 0.20, size.height * 0.70), 38, lowerCloudPaint);
    canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.66), 58, lowerCloudPaint);
    canvas.drawCircle(Offset(size.width * 0.80, size.height * 0.70), 40, lowerCloudPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopTricolorWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Saffron Top Wave
    final saffronPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF6D00), Color(0xFFFF9E00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width * 0.55, 110));

    final p1 = Path()
      ..lineTo(size.width * 0.46, 0)
      ..cubicTo(size.width * 0.32, 48, size.width * 0.14, 72, 0, 88)
      ..close();
    canvas.drawPath(p1, saffronPaint);

    // White Separator Wave
    final p2 = Path()
      ..moveTo(size.width * 0.46, 0)
      ..lineTo(size.width * 0.54, 0)
      ..cubicTo(size.width * 0.36, 72, size.width * 0.16, 102, 0, 118)
      ..lineTo(0, 88)
      ..cubicTo(size.width * 0.14, 72, size.width * 0.32, 48, size.width * 0.46, 0)
      ..close();
    canvas.drawPath(p2, Paint()..color = Colors.white);

    // Green Wave
    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0E7A04), Color(0xFF19A30E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width * 0.65, 165));

    final p3 = Path()
      ..moveTo(size.width * 0.54, 0)
      ..lineTo(size.width * 0.62, 0)
      ..cubicTo(size.width * 0.38, 102, size.width * 0.18, 134, 0, 152)
      ..lineTo(0, 118)
      ..cubicTo(size.width * 0.16, 102, size.width * 0.36, 72, size.width * 0.54, 0)
      ..close();
    canvas.drawPath(p3, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomTricolorWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Base white curve behind loader
    final whiteBg = Path()
      ..moveTo(0, 52)
      ..quadraticBezierTo(size.width * 0.30, 10, size.width * 0.62, 42)
      ..quadraticBezierTo(size.width * 0.84, 64, size.width, 28)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(whiteBg, Paint()..color = Colors.white);

    // Saffron Ribbon
    final saffronPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF7B00), Color(0xFFFF9E00), Color(0xFFFF6D00)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final p1 = Path()
      ..moveTo(0, 34)
      ..quadraticBezierTo(size.width * 0.28, -8, size.width * 0.62, 30)
      ..quadraticBezierTo(size.width * 0.85, 56, size.width, 10)
      ..lineTo(size.width, 30)
      ..quadraticBezierTo(size.width * 0.83, 72, size.width * 0.59, 46)
      ..quadraticBezierTo(size.width * 0.26, 12, 0, 62)
      ..close();
    canvas.drawPath(p1, saffronPaint);

    // Green Right Curve
    final greenPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF19A30E), Color(0xFF0E7A04)],
      ).createShader(Rect.fromLTWH(size.width * 0.5, 40, size.width * 0.5, 62));

    final p2 = Path()
      ..moveTo(size.width * 0.56, 62)
      ..quadraticBezierTo(size.width * 0.84, 82, size.width, 44)
      ..lineTo(size.width, 82)
      ..quadraticBezierTo(size.width * 0.80, 102, size.width * 0.56, 62)
      ..close();
    canvas.drawPath(p2, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DetailedShoppingBagPainter extends CustomPainter {
  final double tagSwingAngle;
  final double sparkleScale;

  _DetailedShoppingBagPainter({
    required this.tagSwingAngle,
    required this.sparkleScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // 1. Red Speed Lines on Left of Bag
    final speedPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE51919), Color(0xFFFF8A8A)],
      ).createShader(const Rect.fromLTWH(10, 70, 70, 45))
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6.5;

    canvas.drawLine(const Offset(42, 76), const Offset(76, 74), speedPaint);
    canvas.drawLine(const Offset(26, 92), const Offset(68, 89), speedPaint);
    canvas.drawLine(const Offset(14, 108), const Offset(62, 105), speedPaint);

    // 2. Back Bag Handle
    final handlePaint = Paint()
      ..color = const Color(0xFFB80000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round;

    final backHandle = Path()
      ..moveTo(cx - 26, 56)
      ..cubicTo(cx - 22, 6, cx + 32, 6, cx + 34, 58);
    canvas.drawPath(backHandle, handlePaint);

    // 3. Front Bag Handle
    final frontHandle = Path()
      ..moveTo(cx - 38, 66)
      ..cubicTo(cx - 34, 10, cx + 20, 10, cx + 22, 66);
    canvas.drawPath(
      frontHandle,
      handlePaint..color = const Color(0xFFE60B16),
    );

    // 4. Bag Body (3D Red Gradient)
    final bagPath = Path()
      ..moveTo(cx - 56, 54)
      ..lineTo(cx + 38, 58)
      ..lineTo(cx + 62, 154)
      ..lineTo(cx - 78, 148)
      ..close();

    final bagPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF2B2B), Color(0xFFE00000), Color(0xFFA80000)],
        stops: [0.0, 0.55, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(cx - 80, 50, 145, 110));

    canvas.drawShadow(bagPath, const Color(0x55000000), 10, false);
    canvas.drawPath(bagPath, bagPaint);

    // Subtle Glossy Highlight on Top-Left of Bag
    final glossPath = Path()
      ..moveTo(cx - 53, 57)
      ..lineTo(cx + 12, 60)
      ..lineTo(cx - 20, 96)
      ..lineTo(cx - 64, 94)
      ..close();
    canvas.drawPath(
      glossPath,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );

    // Bag Right Side Fold (3D depth)
    final sidePath = Path()
      ..moveTo(cx + 38, 58)
      ..lineTo(cx + 62, 154)
      ..lineTo(cx + 36, 154)
      ..close();
    canvas.drawPath(sidePath, Paint()..color = const Color(0xFF8C0000));

    // Handle Attachment Grommets
    canvas.drawCircle(Offset(cx - 38, 66), 4, Paint()..color = const Color(0xFF9E0000));
    canvas.drawCircle(Offset(cx + 22, 66), 4, Paint()..color = const Color(0xFF9E0000));

    // 5. White "%" Symbol on Bag
    final percentPainter = TextPainter(
      text: TextSpan(
        text: '%',
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 66,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    canvas.save();
    canvas.translate(cx - 42, 70);
    canvas.rotate(0.08);
    percentPainter.paint(canvas, Offset.zero);
    canvas.restore();

    // 6. Tag String Loop
    final stringPath = Path()
      ..moveTo(cx + 28, 58)
      ..quadraticBezierTo(cx + 50, 44, cx + 52, 74);
    canvas.drawPath(
      stringPath,
      Paint()
        ..color = const Color(0xFFA80000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // 7. Swinging Yellow "Best Deals" Price Tag
    canvas.save();
    canvas.translate(cx + 52, 72);
    canvas.rotate(-0.18 + tagSwingAngle);

    final tagRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -6, 66, 74),
      const Radius.circular(11),
    );
    final tagPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEE00), Color(0xFFFFB700), Color(0xFFFF9800)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(tagRect.outerRect);

    canvas.drawShadow(Path()..addRRect(tagRect), Colors.black38, 6, false);
    canvas.drawRRect(tagRect, tagPaint);

    // Tag Hole
    canvas.drawCircle(const Offset(5, 6), 5, Paint()..color = const Color(0xFFCC7700));
    canvas.drawCircle(const Offset(5, 6), 2.8, Paint()..color = Colors.white);

    // "Best Deals" Text
    final tagText = TextPainter(
      text: TextSpan(
        text: 'Best\nDeals',
        style: GoogleFonts.poppins(
          color: const Color(0xFFA30000),
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          height: 1.08,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 62);
    tagText.paint(canvas, const Offset(-16, 17));

    // Curved Red Underline inside Tag
    final underlinePath = Path()
      ..moveTo(-5, 56)
      ..quadraticBezierTo(15, 50, 35, 54);
    canvas.drawPath(
      underlinePath,
      Paint()
        ..color = const Color(0xFFA30000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // 8. Tricolor Swoosh Under Bag
    final whiteSwoosh = Path()
      ..moveTo(26, 168)
      ..quadraticBezierTo(cx - 24, 126, cx + 26, 155)
      ..quadraticBezierTo(cx + 72, 176, 240, 142)
      ..quadraticBezierTo(cx + 70, 194, cx + 20, 172)
      ..quadraticBezierTo(cx - 24, 144, 26, 168)
      ..close();
    canvas.drawPath(whiteSwoosh, Paint()..color = Colors.white);

    final saffronSwoosh = Path()
      ..moveTo(28, 166)
      ..quadraticBezierTo(cx - 26, 124, cx + 26, 152)
      ..quadraticBezierTo(cx + 72, 172, 242, 140)
      ..quadraticBezierTo(cx + 72, 186, cx + 22, 164)
      ..quadraticBezierTo(cx - 26, 138, 28, 166)
      ..close();
    canvas.drawPath(saffronSwoosh, Paint()..color = const Color(0xFFFF8C00));

    final greenSwoosh = Path()
      ..moveTo(28, 174)
      ..quadraticBezierTo(cx - 22, 140, cx + 22, 168)
      ..quadraticBezierTo(cx + 68, 190, 228, 158)
      ..quadraticBezierTo(cx + 66, 202, cx + 18, 180)
      ..quadraticBezierTo(cx - 22, 153, 28, 174)
      ..close();
    canvas.drawPath(greenSwoosh, Paint()..color = const Color(0xFF138808));

    // 9. Twinkling 4-Point Sparkles
    _drawSparkle(canvas, const Offset(30, 62), 9 * sparkleScale, const Color(0xFFFF9800));
    _drawSparkle(canvas, const Offset(44, 128), 6 * sparkleScale, const Color(0xFFFF9800));
    _drawSparkle(canvas, const Offset(224, 34), 12 * sparkleScale, const Color(0xFFFF9800));
    _drawSparkle(canvas, const Offset(242, 62), 9 * sparkleScale, const Color(0xFF138808));
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DetailedShoppingBagPainter oldDelegate) =>
      oldDelegate.tagSwingAngle != tagSwingAngle ||
          oldDelegate.sparkleScale != sparkleScale;
}

class _TricolorOPainter extends CustomPainter {
  final double chakraAngle;
  _TricolorOPainter({required this.chakraAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.34),
      Paint()..color = const Color(0xFFFF8C00),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.34, size.width, size.height * 0.32),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.66, size.width, size.height * 0.34),
      Paint()..color = const Color(0xFF138808),
    );
    canvas.restore();

    // 24-Spoke Spinning Ashoka Chakra
    final chakraRadius = radius * 0.38;
    final ringPaint = Paint()
      ..color = const Color(0xFF000080)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, chakraRadius, ringPaint);
    canvas.drawCircle(center, 1.5, Paint()..color = const Color(0xFF000080));

    final spokePaint = Paint()
      ..color = const Color(0xFF000080)
      ..strokeWidth = 0.7;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(chakraAngle);
    for (int i = 0; i < 24; i++) {
      final a = (i * math.pi) / 12;
      canvas.drawLine(
        Offset.zero,
        Offset(math.cos(a) * chakraRadius, math.sin(a) * chakraRadius),
        spokePaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TricolorOPainter oldDelegate) =>
      oldDelegate.chakraAngle != chakraAngle;
}

class _AccentRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF8C00)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(2, 12), const Offset(6, 0), paint);
    canvas.drawLine(const Offset(7, 17), const Offset(19, 7), paint);
    canvas.drawLine(const Offset(10, 22), const Offset(22, 20), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TaglineSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width * 0.48, -2, size.width, 4)
      ..quadraticBezierTo(size.width * 0.48, 5, 0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFF8C00));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DetailedIndiaSkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF3C8A4), Color(0xFFFAE2CC)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Ground Base
    canvas.drawRect(Rect.fromLTWH(0, h - 18, w, 18), paint);

    // Trees Silhouette
    for (final x in [0.04, 0.08, 0.12, 0.28, 0.62, 0.94, 0.98]) {
      canvas.drawCircle(Offset(w * x, h - 20), 12, paint);
    }

    // 1. Qutub Minar (Left) with Balconies
    final qx = w * 0.19;
    final qutub = Path()
      ..moveTo(qx - 14, h - 18)
      ..lineTo(qx - 6, 16)
      ..lineTo(qx + 6, 16)
      ..lineTo(qx + 14, h - 18)
      ..close();
    canvas.drawPath(qutub, paint);
    // Qutub Balconies
    canvas.drawRect(Rect.fromCenter(center: Offset(qx, 42), width: 18, height: 4), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(qx, 70), width: 22, height: 4), paint);
    canvas.drawRect(Rect.fromCenter(center: Offset(qx, 98), width: 26, height: 4), paint);

    // Small Dome between Qutub & India Gate
    final dx = w * 0.31;
    canvas.drawCircle(Offset(dx, h - 42), 14, paint);
    canvas.drawRect(Rect.fromLTWH(dx - 18, h - 42, 36, 24), paint);

    // 2. India Gate (Center)
    final gx = w * 0.49;
    final gw = w * 0.20;
    canvas.drawRect(Rect.fromLTWH(gx - gw / 2, 36, gw, h - 54), paint);
    // Top Cornices
    canvas.drawRect(Rect.fromLTWH(gx - gw * 0.54, 34, gw * 1.08, 6), paint);
    canvas.drawRect(Rect.fromLTWH(gx - gw * 0.44, 26, gw * 0.88, 9), paint);
    canvas.drawRect(Rect.fromLTWH(gx - gw * 0.34, 21, gw * 0.68, 6), paint);

    // India Gate Arch Cutout
    final archPaint = Paint()..color = const Color(0xFFFFF4E8);
    final arch = Path()
      ..moveTo(gx - gw * 0.21, h - 18)
      ..lineTo(gx - gw * 0.21, 78)
      ..arcToPoint(
        Offset(gx + gw * 0.21, 78),
        radius: Radius.circular(gw * 0.21),
      )
      ..lineTo(gx + gw * 0.21, h - 18)
      ..close();
    canvas.drawPath(arch, archPaint);

    // 3. Taj Mahal (Right)
    final tx = w * 0.79;
    // Main Dome + Spire
    canvas.drawLine(
      Offset(tx, 30),
      Offset(tx, 46),
      Paint()
        ..color = const Color(0xFFF3C8A4)
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(Offset(tx, 64), 22, paint);
    // Side Chhatri Domes
    canvas.drawCircle(Offset(tx - 24, 72), 9, paint);
    canvas.drawCircle(Offset(tx + 24, 72), 9, paint);
    // Main Building Base
    canvas.drawRect(Rect.fromLTWH(tx - 38, 72, 76, h - 90), paint);
    // 4 Minarets
    canvas.drawRect(Rect.fromLTWH(tx - 54, 48, 5, h - 66), paint);
    canvas.drawRect(Rect.fromLTWH(tx - 44, 56, 4, h - 74), paint);
    canvas.drawRect(Rect.fromLTWH(tx + 40, 56, 4, h - 74), paint);
    canvas.drawRect(Rect.fromLTWH(tx + 49, 48, 5, h - 66), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DotSpinnerPainter extends CustomPainter {
  final double progress;
  _DotSpinnerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const dotCount = 10;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final activeIndex = (progress * dotCount).floor();

    for (int i = 0; i < dotCount; i++) {
      final angle = (i * 2 * math.pi / dotCount) - (math.pi / 2);
      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final dist = (i - activeIndex + dotCount) % dotCount;
      final alpha = (255 * (1.0 - (dist / dotCount) * 0.85)).toInt();
      canvas.drawCircle(
        pos,
        dist == 0 ? 3.5 : 2.6,
        Paint()..color = Color.fromARGB(alpha, 229, 25, 25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DotSpinnerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}