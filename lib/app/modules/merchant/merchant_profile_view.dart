// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/services/razorpay_service.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import '../../data/services/auth_api_service.dart';
import '../../routes/app_routes.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant account profile screen with store stats, menu options, and logout.
class MerchantProfileScreen extends StatelessWidget {
  const MerchantProfileScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  Future<void> _logout() async {
    if (Get.isRegistered<AuthApiService>()) {
      await Get.find<AuthApiService>().logout();
    } else if (Get.isRegistered<GetStorage>()) {
      final storage = Get.find<GetStorage>();
      await storage.remove(StorageKeys.accessToken);
      await storage.remove(StorageKeys.userProfile);
      await storage.remove(StorageKeys.userRole);
    }
    Get.offAllNamed(AppRoutes.chooseRole);
  }

  void _showSubscriptionSheet(
    BuildContext context,
    MerchantDashboardController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Merchant Subscription Plans',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 12),
            for (final plan in const [
              (name: 'Free', desc: 'Free • Basic Store Listing', price: 0.0),
              (
                name: 'Basic',
                desc: '₹999/mo • Featured Deals + Analytics',
                price: 999.0,
              ),
              (
                name: 'Premium',
                desc: '₹2,499/mo • Priority Ads + Zero Commission',
                price: 2499.0,
              ),
            ])
              ListTile(
                leading: const Icon(
                  Icons.workspace_premium_rounded,
                  color: _primaryRed,
                ),
                title: Text(
                  plan.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(plan.desc),
                trailing: Obx(
                  () => controller.subscriptionPlan.value.toLowerCase() ==
                          plan.name.toLowerCase()
                      ? const Icon(Icons.check_circle, color: _green)
                      : const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
                onTap: () async {
                  if (ctx.mounted) Navigator.pop(ctx);
                  bool paid = true;
                  if (plan.price > 0 && Get.isRegistered<RazorpayService>()) {
                    paid = await Get.find<RazorpayService>().startCheckout(
                      amount: plan.price,
                      purpose: 'merchant_subscription',
                      referenceId: controller.storeId.value,
                      description: '${plan.name} Merchant Subscription',
                    );
                  }
                  if (!paid) return;
                  final ok = await controller.upgradeSubscription(
                    plan: plan.name,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Subscribed to ${plan.name} plan!'
                              : 'Could not update subscription',
                        ),
                        backgroundColor: ok ? _green : _primaryRed,
                      ),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final controller = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());
    final menuItems = [
      (
        icon: Icons.storefront_outlined,
        bg: const Color(0xFFE3F2FD),
        fg: const Color(0xFF1976D2),
        title: 'Store Details',
        sub: 'Address, Timings, Category',
        onTap: () => Get.toNamed(AppRoutes.storeProfile),
      ),
      (
        icon: Icons.workspace_premium_outlined,
        bg: const Color(0xFFFFF3E0),
        fg: const Color(0xFFEF6C00),
        title: 'Subscription Plan',
        sub: 'Upgrade store benefits',
        onTap: () => _showSubscriptionSheet(context, controller),
      ),
      (
        icon: Icons.settings_rounded,
        bg: const Color(0xFFE8EEF5),
        fg: _navy,
        title: 'Business Settings',
        sub: 'GST, Bank & Payouts',
        onTap: () => Get.toNamed(AppRoutes.settlementLedger),
      ),
      (
        icon: Icons.help_outline_rounded,
        bg: const Color(0xFFE3F2FD),
        fg: const Color(0xFF1976D2),
        title: 'Help & Support',
        sub: 'FAQs, Contact Us',
        onTap: () => Get.toNamed(AppRoutes.merchantHelpSupport),
      ),
      (
        icon: Icons.info_outline_rounded,
        bg: const Color(0xFFE8EEF5),
        fg: _navy,
        title: 'About Discount India',
        sub: 'Version 2.1.0',
        onTap: () {},
      ),
    ];

    return AppBackgroundScaffold(
      overlayOpacity: 0.22,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 4),
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.h(12),
              Responsive.w(12),
              Responsive.h(6),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back<void>(),
                  child: const CircleAvatar(
                    radius: 19,
                    backgroundColor: _navy,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Profile',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Get.toNamed(AppRoutes.storeProfile),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: _navy,
                    size: Responsive.sp(22),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(24),
              ),
              child: ResponsiveContainer(
                  child: Obx(
                    () => Column(
                      children: [
                        // 2. Storefront Avatar + Camera Badge
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: Responsive.w(104),
                              height: Responsive.w(104),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4EEF8),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFC5D7EB),
                                  width: 2.5,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: controller.storeImageUrl.value.isNotEmpty
                                  ? AppNetworkImage(
                                      imageUrl: controller.storeImageUrl.value,
                                      width: Responsive.w(104),
                                      height: Responsive.w(104),
                                      fit: BoxFit.cover,
                                      fallbackIcon: Icons.storefront_rounded,
                                      fallbackColor: _primaryRed,
                                    )
                                  : Icon(
                                      Icons.storefront_rounded,
                                      color: _primaryRed,
                                      size: Responsive.sp(54),
                                    ),
                            ),
                            const Positioned(
                              right: 0,
                              bottom: 0,
                              child: CircleAvatar(
                                radius: 17,
                                backgroundColor: Colors.white,
                                child: CircleAvatar(
                                  radius: 14,
                                  backgroundColor: _navy,
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: Responsive.h(12)),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                controller.storeName.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(20),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                            ),
                            if (controller.isVerified.value) ...[
                              SizedBox(width: Responsive.w(6)),
                              Icon(
                                Icons.verified_rounded,
                                color: _green,
                                size: Responsive.sp(21),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: Responsive.h(3)),
                        Text(
                          controller.storeId.value.isNotEmpty
                              ? 'Store ID: ${controller.storeId.value}'
                              : controller.ownerName.value,
                          style: TextStyle(
                            fontSize: Responsive.sp(14),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5A6B7C),
                          ),
                        ),

                        SizedBox(height: Responsive.h(16)),

                        // 3. Soft Blue Stats Strip
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(16),
                            vertical: Responsive.h(14),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF4FC),
                            borderRadius: BorderRadius.circular(
                              Responsive.r(18),
                            ),
                            border: Border.all(
                              color: const Color(0xFFD2E2F5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Sales',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(13.5),
                                        fontWeight: FontWeight.w600,
                                        color: _navy,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(4)),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            controller.todaySales.value,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(20),
                                              fontWeight: FontWeight.w900,
                                              color: _navy,
                                            ),
                                          ),
                                        ),
                                        if (controller
                                            .growthLabel.value.isNotEmpty) ...[
                                          SizedBox(width: Responsive.w(6)),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: Responsive.w(7),
                                              vertical: Responsive.h(3),
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE0F5E6),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              controller.growthLabel.value,
                                              style: TextStyle(
                                                color: _green,
                                                fontSize: Responsive.sp(11.5),
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 44,
                                color: const Color(0xFFC8D8EB),
                              ),
                              SizedBox(width: Responsive.w(14)),
                              Expanded(
                                flex: 4,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Rating',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(13.5),
                                        fontWeight: FontWeight.w600,
                                        color: _navy,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(4)),
                                    Row(
                                      children: [
                                        Text(
                                          controller.storeRating.value,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(20),
                                            fontWeight: FontWeight.w900,
                                            color: _navy,
                                          ),
                                        ),
                                        SizedBox(width: Responsive.w(5)),
                                        Icon(
                                          Icons.star_rounded,
                                          color: const Color(0xFFFFB300),
                                          size: Responsive.sp(22),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                    SizedBox(height: Responsive.h(16)),

                    // 4. White Menu Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.06),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: menuItems.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 70,
                            color: Color(0xFFEDF1F5),
                          ),
                          itemBuilder: (context, index) {
                            final item = menuItems[index];
                            return ListTile(
                              onTap: item.onTap,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(16),
                                vertical: Responsive.h(4),
                              ),
                              leading: CircleAvatar(
                                radius: Responsive.r(21),
                                backgroundColor: item.bg,
                                child: Icon(
                                  item.icon,
                                  color: item.fg,
                                  size: Responsive.sp(22),
                                ),
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: Responsive.sp(15.5),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                              subtitle: Text(
                                item.sub,
                                style: TextStyle(
                                  fontSize: Responsive.sp(12.5),
                                  color: const Color(0xFF5A6B7C),
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF8C9AA8),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: Responsive.h(18)),

                    // 5. Log Out Red CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(52),
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: _primaryRed.withValues(alpha: 0.35),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              Responsive.r(14),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded),
                        label: Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: Responsive.sp(16.5),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
