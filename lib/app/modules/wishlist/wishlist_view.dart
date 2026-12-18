// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'wishlist_controller.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 1) {
      Get.toNamed(AppRoutes.stores);
    } else if (idx == 2) {
      Get.toNamed(AppRoutes.wallet);
    } else if (idx == 3) {
      Get.toNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<WishlistController>()
        ? Get.find<WishlistController>()
        : Get.put(WishlistController());

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 3,
        onTap: _handleNavTap,
      ),
      body: Column(
        children: [
          // 1. Top AppBar Row
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(12),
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
                    'My Wishlist',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (controller.items.isEmpty) return;
                    controller.clearWishlist();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Wishlist cleared')),
                    );
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: _primaryRed,
                    size: Responsive.w(25),
                  ),
                ),
              ],
            ),
          ),

          // 2. Wishlist Product Cards
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.items.isEmpty) {
                return const AppLoadingSkeleton(itemCount: 3);
              }
              if (controller.items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.loadWishlist,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: AppEmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Your wishlist is empty',
                      subtitle: 'Save your favorite deals to find them quickly',
                      actionLabel: 'Explore Deals',
                      onAction: () => Get.offAllNamed(AppRoutes.home),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadWishlist,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.w(18),
                    4,
                    Responsive.w(18),
                    Responsive.h(24),
                  ),
                  itemCount: controller.items.length,
                  itemBuilder: (context, index) {
                    final item = controller.items[index];
                    final color = item['color'] as Color;
                    return Container(
                      margin: EdgeInsets.only(bottom: Responsive.h(16)),
                      padding: EdgeInsets.all(Responsive.w(14)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.07),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => controller.removeAt(index),
                            icon: const Icon(
                              Icons.favorite_border_rounded,
                              color: _primaryRed,
                              size: 24,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          SizedBox(width: Responsive.w(10)),
                          GestureDetector(
                            onTap: () => Get.toNamed(
                              AppRoutes.productDetail,
                              arguments: item,
                            ),
                            child: Container(
                              width: Responsive.w(72),
                              height: Responsive.h(78),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                              child: AppNetworkImage(
                                imageUrl: item['imageUrl']?.toString(),
                                fallbackIcon: item['icon'] as IconData,
                                fallbackColor: color,
                                iconSize: Responsive.w(38),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                            ),
                          ),
                          SizedBox(width: Responsive.w(14)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] as String,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16.5),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['price'] as String,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(10)),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    height: 36,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${item['name']} added to cart',
                                            ),
                                            backgroundColor:
                                                const Color(0xFF138808),
                                            duration:
                                                const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _primaryRed,
                                        foregroundColor: Colors.white,
                                        elevation: 2,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      child: Text(
                                        'Add to Cart',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
