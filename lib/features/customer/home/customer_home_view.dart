import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../data/customer_mock_data.dart';
import '../main/customer_main_controller.dart';
import '../widgets/customer_widgets.dart';

/// Screen 6: Customer Home screen with cashback hero banner, quick actions & popular deals.
class CustomerHomeView extends GetView<CustomerMainController> {
  const CustomerHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: r.horizontalPadding,
              vertical: r.h(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar: Location selector + Notification bell
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Obx(
                      () => DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedCity.value,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                          style: TextStyle(
                            fontSize: r.sp(15.5),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          items: const [
                            'Bengaluru',
                            'Mumbai',
                            'New Delhi',
                            'Hyderabad',
                          ]
                              .map(
                                (city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) controller.selectedCity.value = val;
                          },
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () =>
                          Get.toNamed(AppRoutes.customerNotifications),
                      icon: const Icon(Icons.notifications_none_rounded),
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
                SizedBox(height: r.h(10)),

                // Search bar (taps into Product Search Screen 10)
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.productSearch),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.w(14),
                      vertical: r.h(13),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: AppColors.textMuted,
                          size: 21,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search products or stores...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: r.sp(14),
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: r.h(18)),

                // Hero 5% Cashback Banner
                _CashbackHeroBanner(responsive: r),
                SizedBox(height: r.h(20)),

                // Quick Actions Row
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.storefront_rounded,
                        label: 'Nearby\nStores',
                        iconColor: AppColors.primary,
                        bgColor: const Color(0xFFEFF5FF),
                        onTap: () => controller.changeTab(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.grid_view_rounded,
                        label: 'Categories',
                        iconColor: const Color(0xFF7C3AED),
                        bgColor: const Color(0xFFF3E8FF),
                        onTap: () => Get.toNamed(AppRoutes.productSearch),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.local_offer_rounded,
                        label: 'Offers',
                        iconColor: const Color(0xFFEA580C),
                        bgColor: const Color(0xFFFFEDD5),
                        onTap: () =>
                            Get.toNamed(AppRoutes.customerFestivalOffers),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.favorite_rounded,
                        label: 'Wishlist',
                        iconColor: const Color(0xFFDC2626),
                        bgColor: const Color(0xFFFEE2E2),
                        onTap: () => controller.changeTab(1),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(22)),

                // Popular Deals Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Popular Deals',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: r.sp(18),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.productSearch),
                      child: Row(
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(
                              fontSize: r.sp(13.5),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(12)),

                // Popular Deal Cards
                ...CustomerMockData.products.take(3).map(
                      (product) => Padding(
                        padding: EdgeInsets.only(bottom: r.h(12)),
                        child: _DealPreviewCard(
                          product: product,
                          onTap: () => Get.toNamed(AppRoutes.productSearch),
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

class _CashbackHeroBanner extends StatelessWidget {
  const _CashbackHeroBanner({required this.responsive});

  final AppResponsive responsive;

  @override
  Widget build(BuildContext context) {
    final r = responsive;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.w(18), vertical: r.h(18)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF0A33A8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Get 5% Cashback\non Every Purchase',
                  style: TextStyle(
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.22,
                  ),
                ),
                SizedBox(height: r.h(8)),
                Text(
                  'Shop Smart. Save More!',
                  style: TextStyle(
                    fontSize: r.sp(12.5),
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: r.w(68),
            height: r.w(68),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.card_giftcard_rounded,
                  color: Color(0xFFFBBF24),
                  size: 38,
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDE047),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _DealPreviewCard extends StatelessWidget {
  const _DealPreviewCard({required this.product, required this.onTap});

  final ProductDealModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ProductThumbnail(
              name: product.name,
              accentColor: product.accentColor,
              badgeColor: product.badgeColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹${product.price}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '₹${product.originalPrice}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${product.discountPercent}% OFF',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
