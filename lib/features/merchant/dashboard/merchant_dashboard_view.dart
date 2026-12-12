import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../analytics/merchant_analytics_view.dart';
import '../auth/merchant_login_view.dart';
import '../billing/merchant_bill_history_view.dart';
import '../merchant_controller.dart';

/// Screen 4 (Merchant): Merchant Dashboard Shell (Green & Gradient Green Theme).
class MerchantDashboardView extends StatefulWidget {
  const MerchantDashboardView({super.key});

  @override
  State<MerchantDashboardView> createState() => _MerchantDashboardViewState();
}

class _MerchantDashboardViewState extends State<MerchantDashboardView> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          _MerchantHomeTab(),
          MerchantAnalyticsView(),
          MerchantBillHistoryView(),
          _MerchantProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _MerchantNavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                ),
                Expanded(
                  child: _MerchantNavItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'Analytics',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                ),
                Expanded(
                  child: _MerchantNavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Bills',
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ),
                Expanded(
                  child: _MerchantNavItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Profile',
                    selected: _tabIndex == 3,
                    onTap: () => setState(() => _tabIndex = 3),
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

class _MerchantNavItem extends StatelessWidget {
  const _MerchantNavItem({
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
    final color = selected ? AppColors.merchantGreen : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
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

class _MerchantHomeTab extends GetView<MerchantController> {
  const _MerchantHomeTab();

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    final extraTools = [
      ('My Store QR', Icons.qr_code_2_rounded, AppRoutes.merchantStoreQr),
      ('Store Profile', Icons.storefront_rounded, AppRoutes.merchantStoreProfile),
      ('Delivery Orders', Icons.local_shipping_rounded, AppRoutes.merchantDeliveryOrders),
      ('Reservations', Icons.event_available_rounded, AppRoutes.merchantReservations),
      ('Ad Campaigns', Icons.campaign_rounded, AppRoutes.merchantCampaigns),
      ('Settlement Ledger', Icons.receipt_rounded, AppRoutes.merchantLedger),
      ('Withdraw Money', Icons.account_balance_wallet_rounded, AppRoutes.merchantWithdraw),
      ('Scan Barcode', Icons.qr_code_scanner_rounded, AppRoutes.merchantBarcodeScan),
    ];

    return Column(
      children: [
        // Green Gradient Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            r.horizontalPadding,
            MediaQuery.paddingOf(context).top + 14,
            r.horizontalPadding,
            20,
          ),
          decoration: const BoxDecoration(
            gradient: merchantGreenGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, Rahul Kumar',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Merchant ID: #MS1234',
                      style: TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.merchantStoreQr),
                icon: const Icon(Icons.qr_code_2_rounded, color: Colors.white),
              ),
            ],
          ),
        ),

        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Today's Sales Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Today's Sales",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '₹12,560',
                                      style: TextStyle(
                                        fontSize: r.sp(24),
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      '↑ 12%',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.merchantGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.merchantCardStart,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.bar_chart_rounded,
                              color: AppColors.merchantGreen,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.h(14)),

                    // 2x2 KPI Grid
                    Row(
                      children: [
                        const Expanded(
                          child: _MiniKpiCard(
                            icon: Icons.shopping_cart_rounded,
                            label: 'Sales',
                            value: '₹12,560',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: _MiniKpiCard(
                            icon: Icons.receipt_rounded,
                            label: 'Orders',
                            value: '42',
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Expanded(
                          child: _MiniKpiCard(
                            icon: Icons.inventory_2_rounded,
                            label: 'Products',
                            value: '180',
                            color: AppColors.merchantGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Obx(
                            () => _MiniKpiCard(
                              icon: Icons.account_balance_wallet_rounded,
                              label: 'Wallet',
                              value: '₹${controller.availableBalance.value}',
                              color: const Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.h(18)),

                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: r.h(10)),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionBtn(
                            icon: Icons.receipt_long_rounded,
                            label: 'Create Bill',
                            onTap: () =>
                                Get.toNamed(AppRoutes.merchantCreateBill),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionBtn(
                            icon: Icons.inventory_rounded,
                            label: 'Manage Inventory',
                            onTap: () =>
                                Get.toNamed(AppRoutes.merchantInventory),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.h(18)),

                    Text(
                      'Store Management',
                      style: TextStyle(
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: r.h(10)),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: extraTools.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: r.isTablet ? 4 : 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.3,
                      ),
                      itemBuilder: (context, index) {
                        final (title, icon, route) = extraTools[index];
                        return InkWell(
                          onTap: () => Get.toNamed(route),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  icon,
                                  color: AppColors.merchantGreen,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniKpiCard extends StatelessWidget {
  const _MiniKpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  const _QuickActionBtn({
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.merchantCardStart,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.merchantBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.merchantGreen, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MerchantProfileTab extends StatelessWidget {
  const _MerchantProfileTab();

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    final items = [
      (
        'Store Details',
        'Address, Timings, Category',
        Icons.storefront_outlined,
        AppRoutes.merchantStoreProfile,
      ),
      (
        'Business Settings',
        'GST, Bank & Payouts',
        Icons.settings_outlined,
        AppRoutes.merchantLedger,
      ),
      (
        'Notifications',
        'Offers, Orders & Alerts',
        Icons.notifications_none_rounded,
        AppRoutes.merchantNotifications,
      ),
      (
        'Help & Support',
        'FAQs, Contact Us',
        Icons.help_outline_rounded,
        AppRoutes.merchantHelpSupport,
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
                          Get.toNamed(AppRoutes.merchantStoreProfile),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                SizedBox(height: r.h(10)),

                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: AppColors.merchantCardStart,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.merchantBorder,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.store_mall_directory_rounded,
                          color: AppColors.merchantGreen,
                          size: 42,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: AppColors.textPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(12)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'FreshMart Supermarket',
                        style: TextStyle(
                          fontSize: r.sp(18),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.merchantGreen,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Store ID: #MS1234',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(13),
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: r.h(16)),

                // Sales & Rating Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Sales',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  '₹12,560',
                                  style: TextStyle(
                                    fontSize: r.sp(18),
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  '↑ 12%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.merchantGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: AppColors.divider,
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rating',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '4.5',
                                style: TextStyle(
                                  fontSize: r.sp(18),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.accentOrange,
                                size: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(16)),

                ...items.map((item) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: r.h(10)),
                    child: InkWell(
                      onTap: () => Get.toNamed(item.$4),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.$3,
                              color: AppColors.merchantGreen,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.$1,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    item.$2,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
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
                  );
                }),

                InkWell(
                  onTap: () => CustomSnackbar.info(
                    'Discount App Merchant v2.1.0',
                    title: 'About Discount App',
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.merchantGreen,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'About Discount App',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Version 2.1.0',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: r.h(18)),

                CustomButton(
                  label: 'Log Out',
                  gradient: merchantGreenGradient,
                  leadingIcon: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                  onPressed: () => Get.offAllNamed(AppRoutes.chooseRole),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
