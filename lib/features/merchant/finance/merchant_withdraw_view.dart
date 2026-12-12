import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../auth/merchant_login_view.dart';
import '../merchant_controller.dart';

/// Screen 20: Withdraw Money (Bank / UPI) in Blue & Gradient Blue Theme.
class MerchantWithdrawView extends StatefulWidget {
  const MerchantWithdrawView({super.key});

  @override
  State<MerchantWithdrawView> createState() => _MerchantWithdrawViewState();
}

class _MerchantWithdrawViewState extends State<MerchantWithdrawView> {
  final _amountController = TextEditingController(text: '500');
  final _upiController = TextEditingController(text: 'freshmart@okaxis');

  @override
  void dispose() {
    _amountController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<MerchantController>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Withdraw Money',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Available Balance Card (Blue Gradient)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.merchantCardStart,
                        AppColors.merchantCardEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.merchantBorder.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: merchantGreenGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available Balance',
                                style: TextStyle(
                                  fontSize: r.sp(13),
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${controller.availableBalance.value}',
                                style: TextStyle(
                                  fontSize: r.sp(24),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(22)),

                Text(
                  'Select Method',
                  style: TextStyle(
                    fontSize: r.sp(14.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(10)),

                // Bank / UPI Toggle
                Obx(() {
                  final method = controller.withdrawMethod.value;
                  return Row(
                    children: [
                      Expanded(
                        child: _MethodPill(
                          label: 'Bank',
                          selected: method == 'Bank',
                          onTap: () => controller.withdrawMethod.value = 'Bank',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MethodPill(
                          label: 'UPI',
                          selected: method == 'UPI',
                          onTap: () => controller.withdrawMethod.value = 'UPI',
                        ),
                      ),
                    ],
                  );
                }),
                SizedBox(height: r.h(16)),

                Obx(() {
                  if (controller.withdrawMethod.value == 'UPI') {
                    return CustomTextField(
                      controller: _upiController,
                      label: 'UPI ID',
                      hintText: 'merchant@upi',
                      prefixIcon: const Icon(
                        Icons.alternate_email_rounded,
                        color: AppColors.merchantGreen,
                      ),
                    );
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 1.2),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedBank.value,
                        isExpanded: true,
                        items: const [
                          'HDFC Bank ****4321',
                          'ICICI Bank ****8820',
                          'SBI Current ****1094',
                        ]
                            .map(
                              (bank) => DropdownMenuItem(
                                value: bank,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.account_balance_rounded,
                                      color: AppColors.merchantGreen,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        bank,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) controller.selectedBank.value = v;
                        },
                      ),
                    ),
                  );
                }),
                SizedBox(height: r.h(16)),

                CustomTextField(
                  controller: _amountController,
                  label: 'Enter Amount',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 6),
                    child: Text(
                      '₹',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.h(24)),

                CustomButton(
                  label: 'Withdraw Now',
                  gradient: merchantGreenGradient,
                  onPressed: () {
                    final amount =
                        int.tryParse(_amountController.text.trim()) ?? 0;
                    controller.withdrawFunds(amount);
                  },
                ),
                SizedBox(height: r.h(16)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.merchantGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Secure & Instant Transfer',
                      style: TextStyle(
                        fontSize: r.sp(12.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodPill extends StatelessWidget {
  const _MethodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.merchantGreen : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.merchantGreen : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
