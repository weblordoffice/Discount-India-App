import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_responsive.dart';
import '../../core/widgets/custom_button.dart';
import 'choose_role_controller.dart';

class ChooseRoleView extends GetView<ChooseRoleController> {
  const ChooseRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: Stack(
          children: [
            // Soft ambient top-right accent blob
            Positioned(
              top: -r.h(80),
              right: -r.w(70),
              child: Container(
                width: r.w(240),
                height: r.w(240),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryLight.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Soft ambient bottom-left accent blob
            Positioned(
              bottom: -r.h(90),
              left: -r.w(80),
              child: Container(
                width: r.w(260),
                height: r.w(260),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.merchantBorder.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.horizontalPadding,
                    vertical: r.h(24),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                    child: _AnimatedRoleBody(
                      controller: controller,
                      responsive: r,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedRoleBody extends StatefulWidget {
  const _AnimatedRoleBody({
    required this.controller,
    required this.responsive,
  });

  final ChooseRoleController controller;
  final AppResponsive responsive;

  @override
  State<_AnimatedRoleBody> createState() => _AnimatedRoleBodyState();
}

class _AnimatedRoleBodyState extends State<_AnimatedRoleBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Animation<double> _staggerFade(double start, double end) {
    return CurvedAnimation(
      parent: _animController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  Animation<Offset> _staggerSlide(double start, double end) {
    return Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_staggerFade(start, end));
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.responsive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeTransition(
          opacity: _staggerFade(0.0, 0.5),
          child: SlideTransition(
            position: _staggerSlide(0.0, 0.5),
            child: Column(
              children: [
                Text(
                  'Choose Your Role',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(28),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.6,
                  ),
                ),
                SizedBox(height: r.h(8)),
                Text(
                  'Select how you want to continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(15),
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: r.h(30)),

        // Customer Role Card
        FadeTransition(
          opacity: _staggerFade(0.15, 0.7),
          child: SlideTransition(
            position: _staggerSlide(0.15, 0.7),
            child: _RoleOptionCard(
              responsive: r,
              title: 'Continue as\nCustomer',
              subtitle: 'Shop, Compare &\nEarn Cashback',
              gradientColors: const [
                AppColors.customerCardStart,
                AppColors.customerCardEnd,
              ],
              borderColor: AppColors.customerBorder,
              chevronColor: AppColors.primaryDark,
              shadowColor: AppColors.primary,
              iconBadge: _CustomerCartBadge(size: r.w(64)),
              onTap: widget.controller.selectCustomer,
            ),
          ),
        ),
        SizedBox(height: r.h(18)),

        // Merchant Role Card
        FadeTransition(
          opacity: _staggerFade(0.30, 0.85),
          child: SlideTransition(
            position: _staggerSlide(0.30, 0.85),
            child: _RoleOptionCard(
              responsive: r,
              title: 'Continue as\nMerchant',
              subtitle: 'Manage Your Store\n& Grow Business',
              gradientColors: const [
                AppColors.merchantCardStart,
                AppColors.merchantCardEnd,
              ],
              borderColor: AppColors.merchantBorder,
              chevronColor: AppColors.merchantGreen,
              shadowColor: AppColors.merchantGreen,
              iconBadge: _MerchantStoreBadge(size: r.w(64)),
              onTap: widget.controller.selectMerchant,
            ),
          ),
        ),
        SizedBox(height: r.h(26)),

        // "Or" Divider
        FadeTransition(
          opacity: _staggerFade(0.45, 0.95),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 1.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.divider.withValues(alpha: 0.1),
                        AppColors.divider,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: r.w(14)),
                child: Text(
                  'Or',
                  style: TextStyle(
                    fontSize: r.sp(13.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1.2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.divider,
                        AppColors.divider.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.h(22)),

        // Login as Admin Button (using CustomButton)
        FadeTransition(
          opacity: _staggerFade(0.55, 1.0),
          child: SlideTransition(
            position: _staggerSlide(0.55, 1.0),
            child: CustomButton(
              label: 'Login as Admin',
              variant: CustomButtonVariant.outlined,
              borderColor: AppColors.border,
              foregroundColor: AppColors.primaryDark,
              height: 56,
              borderRadius: 16,
              leadingIcon: Icon(
                Icons.verified_user_outlined,
                color: AppColors.primaryDark,
                size: r.w(21),
              ),
              onPressed: widget.controller.loginAsAdmin,
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleOptionCard extends StatefulWidget {
  const _RoleOptionCard({
    required this.responsive,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.borderColor,
    required this.chevronColor,
    required this.shadowColor,
    required this.iconBadge,
    required this.onTap,
  });

  final AppResponsive responsive;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color chevronColor;
  final Color shadowColor;
  final Widget iconBadge;
  final VoidCallback onTap;

  @override
  State<_RoleOptionCard> createState() => _RoleOptionCardState();
}

class _RoleOptionCardState extends State<_RoleOptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.responsive;
    final radius = BorderRadius.circular(22);

    return AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.gradientColors,
          ),
          borderRadius: radius,
          border: Border.all(color: widget.borderColor, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: widget.shadowColor.withValues(alpha: 0.10),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onHighlightChanged: (v) {
              if (mounted) setState(() => _pressed = v);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.w(18),
                vertical: r.h(20),
              ),
              child: Row(
                children: [
                  widget.iconBadge,
                  SizedBox(width: r.w(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: r.sp(18.5),
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.2,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: r.h(6)),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: r.sp(13),
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: r.w(8)),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: widget.chevronColor,
                    size: r.w(28),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerCartBadge extends StatelessWidget {
  const _CustomerCartBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.shopping_cart_rounded,
          color: const Color(0xFF0A47FF),
          size: size * 0.52,
        ),
      ),
    );
  }
}

class _MerchantStoreBadge extends StatelessWidget {
  const _MerchantStoreBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.merchantGreen.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.55, size * 0.52),
          painter: const _StorefrontPainter(),
        ),
      ),
    );
  }
}

/// Custom vector storefront icon with striped awning, window, and door.
class _StorefrontPainter extends CustomPainter {
  const _StorefrontPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shop body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.38, w * 0.76, h * 0.54),
      const Radius.circular(3),
    );
    canvas.drawRRect(bodyRect, Paint()..color = const Color(0xFFE2E8F0));

    // Base plinth
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.88, w * 0.84, h * 0.09),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );

    // Window (left)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.50, w * 0.26, h * 0.24),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF93C5FD),
    );

    // Door (right)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.54, h * 0.50, w * 0.24, h * 0.38),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF1D4ED8),
    );

    // Striped awning (5 scallops)
    const stripeCount = 5;
    final awningTop = h * 0.08;
    final awningBottom = h * 0.40;
    final stripeW = (w * 0.90) / stripeCount;
    final startX = w * 0.05;

    for (var i = 0; i < stripeCount; i++) {
      final isRed = i.isEven;
      final paint = Paint()
        ..color = isRed ? const Color(0xFFEF4444) : const Color(0xFFFBBF24);

      final x0 = startX + i * stripeW;
      final path = Path()
        ..moveTo(x0 + (i == 0 ? 3 : 0), awningTop)
        ..lineTo(x0 + stripeW - (i == stripeCount - 1 ? 3 : 0), awningTop)
        ..lineTo(x0 + stripeW, awningBottom - 4)
        ..quadraticBezierTo(
          x0 + stripeW * 0.5,
          awningBottom + 4,
          x0,
          awningBottom - 4,
        )
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
