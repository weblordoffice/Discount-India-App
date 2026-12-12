import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../main/customer_main_controller.dart';

/// Screen 24: Customer Wallet Home (Blue & Gradient Blue Theme).
class CustomerWalletView extends GetView<CustomerMainController> {
  const CustomerWalletView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'My Wallet',
                      style: TextStyle(
                        fontSize: r.sp(22),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => CustomSnackbar.info(
                        '₹250 cashback credited to your wallet!',
                        title: 'Wallet Alerts',
                      ),
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                  ],
                ),
                SizedBox(height: r.h(12)),

                // Blue Gradient Balance Card
                Container(
                  padding: EdgeInsets.all(r.w(20)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Obx(
                              () => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Available Balance',
                                    style: TextStyle(
                                      fontSize: r.sp(13),
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '₹${controller.walletBalance.value}',
                                    style: TextStyle(
                                      fontSize: r.sp(28),
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: r.h(16)),
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          onPressed: () => controller.addMoney(500),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text(
                            'Add Money',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(20)),

                // 4 Quick Actions
                Row(
                  children: [
                    Expanded(
                      child: _WalletAction(
                        icon: Icons.send_rounded,
                        label: 'Send\nMoney',
                        onTap: () =>
                            Get.toNamed(AppRoutes.customerTransferFamily),
                      ),
                    ),
                    Expanded(
                      child: _WalletAction(
                        icon: Icons.account_balance_rounded,
                        label: 'Withdraw',
                        onTap: () => Get.toNamed(AppRoutes.customerWithdraw),
                      ),
                    ),
                    Expanded(
                      child: _WalletAction(
                        icon: Icons.qr_code_2_rounded,
                        label: 'UPI\nSetup',
                        onTap: () => Get.toNamed(AppRoutes.customerUpiSetup),
                      ),
                    ),
                    Expanded(
                      child: _WalletAction(
                        icon: Icons.history_rounded,
                        label: 'History',
                        onTap: () =>
                            Get.toNamed(AppRoutes.customerBillHistory),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(18)),

                // Quick shortcuts to Bank Details, Family Wallet & Tracking
                Row(
                  children: [
                    Expanded(
                      child: _ShortcutBanner(
                        icon: Icons.account_balance_outlined,
                        label: 'Bank Details',
                        onTap: () =>
                            Get.toNamed(AppRoutes.customerBankDetails),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ShortcutBanner(
                        icon: Icons.groups_rounded,
                        label: 'Family Wallet',
                        onTap: () =>
                            Get.toNamed(AppRoutes.customerFamilyWallet),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(22)),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: r.sp(16.5),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.customerBillHistory),
                      child: const Text(
                        'See All >',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(12)),

                const _TxRow(
                  title: 'Cashback Received',
                  date: '12 Dec, 11:30 AM',
                  amount: '+ ₹250',
                  credit: true,
                ),
                SizedBox(height: r.h(10)),
                const _TxRow(
                  title: 'Money Sent',
                  date: '11 Dec, 04:20 PM',
                  amount: '- ₹500',
                  credit: false,
                ),
                SizedBox(height: r.h(10)),
                const _TxRow(
                  title: 'Add Money',
                  date: '10 Dec, 09:15 AM',
                  amount: '+ ₹1,000',
                  credit: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF5FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutBanner extends StatelessWidget {
  const _ShortcutBanner({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({
    required this.title,
    required this.date,
    required this.amount,
    required this.credit,
  });

  final String title;
  final String date;
  final String amount;
  final bool credit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: credit ? const Color(0xFFDCFCE7) : const Color(0xFFEFF5FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              credit ? Icons.arrow_upward_rounded : Icons.arrow_forward_rounded,
              color: credit ? AppColors.merchantGreen : AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: credit ? AppColors.merchantGreen : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
