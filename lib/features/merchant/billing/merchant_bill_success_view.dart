import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../auth/merchant_login_view.dart';

/// Screen 8 (Merchant): Bill Success + Receipt (Green & Gradient Green Theme).
class MerchantBillSuccessView extends StatelessWidget {
  const MerchantBillSuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final amount = (Get.arguments as int?) ?? 56;
    final cashback = (amount * 0.05).toStringAsFixed(2);
    final commission = (amount * 0.005).toStringAsFixed(2);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: r.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 78,
                      height: 78,
                      decoration: const BoxDecoration(
                        gradient: merchantGreenGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(18)),
                  Text(
                    'Bill Generated Successfully!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(21),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.h(20)),

                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: AppColors.merchantCardStart,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.merchantBorder),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Bill Amount',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹$amount',
                          style: TextStyle(
                            fontSize: r.sp(30),
                            fontWeight: FontWeight.w900,
                            color: AppColors.merchantGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: r.h(12)),

                  _InfoPillCard(
                    icon: Icons.card_giftcard_rounded,
                    iconColor: AppColors.merchantGreen,
                    title: 'Cashback Earned',
                    value: '₹$cashback (5%)',
                  ),
                  SizedBox(height: r.h(10)),
                  _InfoPillCard(
                    icon: Icons.monetization_on_rounded,
                    iconColor: AppColors.accentOrange,
                    title: 'Commission',
                    value: '₹$commission (0.5%)',
                  ),
                  SizedBox(height: r.h(24)),

                  CustomButton(
                    label: 'View Receipt',
                    gradient: merchantGreenGradient,
                    leadingIcon: const Icon(
                      Icons.receipt_long_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                    onPressed: () => CustomSnackbar.success(
                      'Digital receipt shared with customer.',
                      title: 'Receipt Ready',
                    ),
                  ),
                  SizedBox(height: r.h(12)),
                  CustomButton(
                    label: 'New Bill',
                    variant: CustomButtonVariant.outlined,
                    borderColor: AppColors.merchantGreen,
                    foregroundColor: AppColors.merchantGreen,
                    onPressed: () =>
                        Get.offNamed(AppRoutes.merchantCreateBill),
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

class _InfoPillCard extends StatelessWidget {
  const _InfoPillCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
