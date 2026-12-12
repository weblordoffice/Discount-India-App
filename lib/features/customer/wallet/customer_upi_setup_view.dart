import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../main/customer_main_controller.dart';

/// Screen 26: UPI Setup (Blue Theme).
class CustomerUpiSetupView extends GetView<CustomerMainController> {
  const CustomerUpiSetupView({super.key});

  static const _upiApps = [
    ('Google Pay', Icons.g_mobiledata_rounded, Color(0xFF2563EB)),
    ('PhonePe', Icons.currency_rupee_rounded, Color(0xFF6D28D9)),
    ('Paytm', Icons.account_balance_wallet_rounded, Color(0xFF0284C7)),
    ('BHIM UPI', Icons.bolt_rounded, Color(0xFFEA580C)),
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'UPI Setup',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Padding(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: r.h(10)),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF5FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'UPI',
                      style: TextStyle(
                        fontSize: r.sp(28),
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.h(14)),
                Text(
                  'Set up UPI for faster\nand secure payments',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(14.5),
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: r.h(24)),

                Expanded(
                  child: Obx(() {
                    final selected = controller.selectedUpiApp.value;
                    return ListView.separated(
                      itemCount: _upiApps.length,
                      separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                      itemBuilder: (context, index) {
                        final (name, icon, color) = _upiApps[index];
                        final isSelected = name == selected;
                        return InkWell(
                          onTap: () => controller.selectedUpiApp.value = name,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFEFF5FF)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1.1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(icon, color: color, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),

                CustomButton(
                  label: 'Continue',
                  onPressed: () {
                    CustomSnackbar.success(
                      '${controller.selectedUpiApp.value} linked as default UPI.',
                      title: 'UPI Linked',
                    );
                    Get.back();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
