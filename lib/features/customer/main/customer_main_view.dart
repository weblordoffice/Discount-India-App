import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../home/customer_home_view.dart';
import '../stores/nearby_stores_view.dart';
import '../wallet/customer_wallet_view.dart';
import 'customer_main_controller.dart';

/// Main Customer App shell with persistent Bottom Navigation Bar.
class CustomerMainView extends GetView<CustomerMainController> {
  const CustomerMainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Obx(
        () => IndexedStack(
          index: controller.currentTabIndex.value,
          children: const [
            CustomerHomeView(),
            NearbyStoresView(),
            CustomerWalletView(),
            _ProfileTabView(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        final index = controller.currentTabIndex.value;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      selected: index == 0,
                      onTap: () => controller.changeTab(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.storefront_rounded,
                      label: 'Stores',
                      selected: index == 1,
                      onTap: () => controller.changeTab(1),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Wallet',
                      selected: index == 2,
                      onTap: () => controller.changeTab(2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Profile',
                      selected: index == 3,
                      onTap: () => controller.changeTab(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppColors.primarySoft : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTabView extends GetView<CustomerMainController> {
  const _ProfileTabView();

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    final menuItems = [
      (
        'My Orders',
        Icons.calendar_today_outlined,
        () => Get.toNamed(AppRoutes.customerDeliveryTracking),
      ),
      (
        'Bill History',
        Icons.receipt_long_outlined,
        () => Get.toNamed(AppRoutes.customerBillHistory),
      ),
      (
        'Restock Reminders',
        Icons.notifications_active_outlined,
        () => Get.toNamed(AppRoutes.customerReminders),
      ),
      (
        'Affiliate Deals',
        Icons.local_offer_outlined,
        () => Get.toNamed(AppRoutes.customerAffiliateDeals),
      ),
      (
        'Festival Offers',
        Icons.celebration_outlined,
        () => Get.toNamed(AppRoutes.customerFestivalOffers),
      ),
      (
        'Notifications',
        Icons.notifications_none_rounded,
        () => Get.toNamed(AppRoutes.customerNotifications),
      ),
      (
        'Bank & Family Wallet',
        Icons.groups_outlined,
        () => Get.toNamed(AppRoutes.customerFamilyWallet),
      ),
      (
        'Help & Support',
        Icons.help_outline_rounded,
        () => CustomSnackbar.info('Support is available 24/7.'),
      ),
      (
        'About Discount App',
        Icons.info_outline_rounded,
        () => CustomSnackbar.info('Discount App v1.0.0 • 5% Cashback'),
      ),
      (
        'Logout',
        Icons.logout_rounded,
        () => Get.offAllNamed(AppRoutes.chooseRole),
      ),
    ];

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
                      'Profile',
                      style: TextStyle(
                        fontSize: r.sp(22),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () =>
                          Get.toNamed(AppRoutes.customerNotifications),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                SizedBox(height: r.h(14)),

                // Profile Header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xFFE0ECFF),
                      child: Text(
                        'RK',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          fontSize: r.sp(18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rahul Kumar',
                            style: TextStyle(
                              fontSize: r.sp(18),
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'rahul@example.com',
                            style: TextStyle(
                              fontSize: r.sp(13),
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 30,
                            child: ElevatedButton(
                              onPressed: () =>
                                  Get.toNamed(AppRoutes.customerRegister),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primarySoft,
                                foregroundColor: AppColors.primary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Edit Profile',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(18)),

                // Soft Blue Gradient Wallet Balance Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.customerCardStart,
                        AppColors.customerCardEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.customerBorder.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Wallet Balance',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '₹${controller.walletBalance.value}',
                                style: TextStyle(
                                  fontSize: r.sp(20),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => controller.addMoney(500),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Add Money',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(18)),

                ...menuItems.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: r.h(8)),
                    child: InkWell(
                      onTap: item.$3,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(item.$2, color: AppColors.primary, size: 21),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.$1,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
