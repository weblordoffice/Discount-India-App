import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/customer_mock_data.dart';
import '../main/customer_main_controller.dart';

/// Screen 8: Store Detail screen with offer banner, QR Check-in CTA, and highlights.
class StoreDetailView extends StatelessWidget {
  const StoreDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final store =
        (Get.arguments as StoreModel?) ?? CustomerMockData.stores.first;
    final r = AppResponsive.of(context);
    final mainController = Get.isRegistered<CustomerMainController>()
        ? Get.find<CustomerMainController>()
        : null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Storefront Banner
                Stack(
                  children: [
                    Container(
                      height: r.h(220),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            store.accentColor,
                            store.accentColor.withValues(alpha: 0.75),
                            const Color(0xFF0F172A),
                          ],
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: r.w(110),
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.30),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              store.name.split(' ').first,
                              style: TextStyle(
                                fontSize: r.sp(26),
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CircleIconBtn(
                              icon: Icons.arrow_back_rounded,
                              onTap: Get.back,
                            ),
                            if (mainController != null)
                              Obx(() {
                                final isFav = mainController.wishlistStoreIds
                                    .contains(store.id);
                                return _CircleIconBtn(
                                  icon: isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  iconColor: isFav
                                      ? AppColors.error
                                      : AppColors.textPrimary,
                                  onTap: () => mainController.toggleWishlist(
                                    store.id,
                                    store.name,
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.all(r.horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        store.name,
                        style: TextStyle(
                          fontSize: r.sp(22),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: r.h(8)),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.accentOrange,
                            size: 19,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${store.rating.toStringAsFixed(1)} (${store.reviewsCount})',
                            style: TextStyle(
                              fontSize: r.sp(13.5),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.textSecondary,
                            size: 17,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            store.distance,
                            style: TextStyle(
                              fontSize: r.sp(13.5),
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: r.h(14)),
                      _InfoLine(
                        icon: Icons.place_outlined,
                        text: store.address,
                      ),
                      SizedBox(height: r.h(8)),
                      _InfoLine(
                        icon: Icons.access_time_rounded,
                        text: store.hours,
                      ),
                      SizedBox(height: r.h(18)),

                      // Green Offer Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.merchantBorder.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                        child: Text(
                          store.offerBanner,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: r.sp(16),
                            fontWeight: FontWeight.w800,
                            color: AppColors.merchantGreen,
                            height: 1.3,
                          ),
                        ),
                      ),
                      SizedBox(height: r.h(16)),

                      CustomButton(
                        label: 'View Store QR / Check-in',
                        onPressed: () =>
                            Get.toNamed(AppRoutes.storeQr, arguments: store),
                      ),
                      SizedBox(height: r.h(22)),

                      Text(
                        'Store Highlights',
                        style: TextStyle(
                          fontSize: r.sp(16),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: r.h(10)),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: store.highlights
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: r.sp(12.5),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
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

class _CircleIconBtn extends StatelessWidget {
  const _CircleIconBtn({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textPrimary,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
