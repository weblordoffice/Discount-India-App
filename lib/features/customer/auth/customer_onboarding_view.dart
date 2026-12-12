import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../widgets/customer_widgets.dart';

/// Screen 1: Customer Onboarding with cashback hero graphic and Get Started CTA.
class CustomerOnboardingView extends StatelessWidget {
  const CustomerOnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: r.horizontalPadding,
                vertical: r.h(20),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: Get.back,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: AppColors.textPrimary,
                        tooltip: 'Back',
                      ),
                    ),
                    SizedBox(height: r.h(8)),
                    const BrandBagLogo(size: 66),
                    SizedBox(height: r.h(16)),
                    Text(
                      'Discount App',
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
                      'Smart Savings &\nMulti-Store Price Discovery',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(15),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: r.h(28)),

                    // Illustrated hero card with 5% Cashback badge
                    _OnboardingHeroCard(responsive: r),

                    SizedBox(height: r.h(22)),
                    // Dot indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Dot(active: true, width: r.w(18)),
                        SizedBox(width: r.w(6)),
                        _Dot(active: false, width: r.w(7)),
                        SizedBox(width: r.w(6)),
                        _Dot(active: false, width: r.w(7)),
                      ],
                    ),
                    SizedBox(height: r.h(28)),

                    CustomButton(
                      label: 'Get Started',
                      trailingIcon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Get.toNamed(AppRoutes.customerLogin),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeroCard extends StatelessWidget {
  const _OnboardingHeroCard({required this.responsive});

  final AppResponsive responsive;

  @override
  Widget build(BuildContext context) {
    final r = responsive;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: r.w(20), vertical: r.h(24)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEEF5FF), Color(0xFFE0ECFF)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.16),
          width: 1.2,
        ),
      ),
      child: SizedBox(
        height: r.h(200),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft storefront silhouettes in background
            Positioned(
              left: 8,
              top: 12,
              child: Icon(
                Icons.storefront_rounded,
                size: r.w(62),
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
            ),
            Positioned(
              right: 14,
              top: 8,
              child: Icon(
                Icons.local_offer_rounded,
                size: r.w(54),
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
            ),

            // Central shopping illustration
            Positioned(
              left: r.w(22),
              bottom: r.h(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: r.w(116),
                    height: r.w(116),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_rounded,
                          size: r.w(54),
                          color: AppColors.primary,
                        ),
                        Positioned(
                          right: r.w(22),
                          bottom: r.w(22),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: AppColors.accentOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.percent_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: r.h(12)),
                  Text(
                    'Compare & Save Daily',
                    style: TextStyle(
                      fontSize: r.sp(13),
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),

            // Floating Green 5% Cashback Badge
            Positioned(
              right: r.w(12),
              bottom: r.h(14),
              child: Container(
                width: r.w(124),
                height: r.w(124),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF22C55E), Color(0xFF15803D)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.34),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Get',
                      style: TextStyle(
                        fontSize: r.sp(13),
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    Text(
                      '5%',
                      style: TextStyle(
                        fontSize: r.sp(34),
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      'Cashback',
                      style: TextStyle(
                        fontSize: r.sp(12.5),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.width});

  final bool active;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 7,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.border,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
