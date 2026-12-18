// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'affiliate_controller.dart';

class FestivalOffersScreen extends StatelessWidget {
  const FestivalOffersScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AffiliateController>()
        ? Get.find<AffiliateController>()
        : Get.put(AffiliateController());

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(10),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.w(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Festival Offers',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadFestivals,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(18),
                  4,
                  Responsive.w(18),
                  Responsive.h(28),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      children: [
                        // 2. Royal Purple Diwali Special Banner
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(20),
                            vertical: Responsive.h(22),
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF311B92), Color(0xFF6A1B9A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius:
                                BorderRadius.circular(Responsive.r(22)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4A148C)
                                    .withValues(alpha: 0.3),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Diwali Special',
                                style: TextStyle(
                                  fontSize: Responsive.sp(26),
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFFFFD54F),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Up to 70% OFF',
                                style: TextStyle(
                                  fontSize: Responsive.sp(20),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: Responsive.h(16)),
                              ElevatedButton(
                                onPressed: () =>
                                    Get.toNamed(AppRoutes.products),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFCA28),
                                  foregroundColor: _navy,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 26,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                child: Text(
                                  'Shop Now',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: Responsive.sp(14.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(18)),

                        // 3. Festival Offer Cards
                        Obx(() {
                          if (controller.isLoadingFestivals.value &&
                              controller.festivals.isEmpty) {
                            return const AppLoadingSkeleton(itemCount: 3);
                          }
                          if (controller.festivals.isEmpty) {
                            return const AppEmptyState(
                              icon: Icons.celebration_outlined,
                              title: 'No festival offers right now',
                              subtitle: 'Pull down to refresh',
                            );
                          }
                          return Column(
                            children: controller.festivals.map((item) {
                              final color = item['color'] as Color;
                              return Container(
                                margin:
                                    EdgeInsets.only(bottom: Responsive.h(14)),
                                padding: EdgeInsets.all(Responsive.w(14)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(18)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _navy.withValues(alpha: 0.06),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: Responsive.w(66),
                                      height: Responsive.w(66),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(
                                          Responsive.r(14),
                                        ),
                                      ),
                                      child: AppNetworkImage(
                                        imageUrl: item['imageUrl']?.toString(),
                                        fallbackIcon: item['icon'] as IconData,
                                        fallbackColor: color,
                                        iconSize: Responsive.w(34),
                                        borderRadius: BorderRadius.circular(
                                          Responsive.r(14),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.w(14)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['title'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(16),
                                              fontWeight: FontWeight.w800,
                                              color: _navy,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['sub'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(13.5),
                                              color: const Color(0xFF4A5D73),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_today_outlined,
                                                size: 13,
                                                color: Color(0xFF7A8B9C),
                                              ),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  item['valid'] as String,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: Responsive.sp(12),
                                                    color:
                                                        const Color(0xFF7A8B9C),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _primaryRed,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        item['off'] as String,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: Responsive.sp(13),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF7A8B9C),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        }),
                      ],
                    ),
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
