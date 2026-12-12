import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../main/customer_main_controller.dart';

/// Screen 30: Transfer to Family Wallet (Blue Theme).
class CustomerTransferFamilyView extends StatefulWidget {
  const CustomerTransferFamilyView({super.key});

  @override
  State<CustomerTransferFamilyView> createState() =>
      _CustomerTransferFamilyViewState();
}

class _CustomerTransferFamilyViewState
    extends State<CustomerTransferFamilyView> {
  final _amountController = TextEditingController(text: '500');
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<CustomerMainController>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Transfer to Family Wallet',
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
                // You -> Family Balance Visual
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.customerCardStart,
                        AppColors.customerCardEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _WalletNode(
                          label: 'You',
                          amount: '₹${controller.walletBalance.value}',
                          icon: Icons.person_rounded,
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        _WalletNode(
                          label: 'Family',
                          amount: '₹${controller.familyBalance.value}',
                          icon: Icons.groups_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: r.h(22)),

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
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.h(12)),

                Row(
                  children: [100, 500, 1000].map((amt) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: OutlinedButton(
                          onPressed: () =>
                              _amountController.text = amt.toString(),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            '₹$amt',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: r.h(18)),

                CustomTextField(
                  controller: _noteController,
                  label: 'Add Note (Optional)',
                  hintText: 'e.g. For groceries',
                ),
                SizedBox(height: r.h(26)),

                CustomButton(
                  label: 'Transfer Now',
                  onPressed: () {
                    final amt =
                        int.tryParse(_amountController.text.trim()) ?? 0;
                    controller.transferToFamily(amt);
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

class _WalletNode extends StatelessWidget {
  const _WalletNode({
    required this.label,
    required this.amount,
    required this.icon,
  });

  final String label;
  final String amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: Colors.white,
          child: Icon(icon, color: AppColors.primary, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
