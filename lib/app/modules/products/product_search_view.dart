// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'products_controller.dart';

class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF138808);

  ProductsController get _controller => Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : Get.put(ProductsController());

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    final initialCat = (args is Map && args['category'] != null)
        ? args['category'].toString()
        : null;
    _controller.loadProducts(category: initialCat);
  }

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
    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: _handleNavTap,
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(18),
              Responsive.h(14),
              Responsive.w(18),
              Responsive.h(14),
            ),
            child: Container(
              height: Responsive.h(50),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Responsive.r(14)),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (v) => _controller.searchQuery.value = v,
                onSubmitted: (v) => _controller.loadProducts(query: v),
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search_rounded, color: _navy),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mic_none_rounded, color: _navy),
                      SizedBox(width: 10),
                      Icon(Icons.tune_rounded, color: _navy),
                      SizedBox(width: 12),
                    ],
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // 2. Category Filter Chips
          SizedBox(
            height: Responsive.h(40),
            child: Obx(
              () => ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                scrollDirection: Axis.horizontal,
                itemCount: _controller.filterPills.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final cat = _controller.filterPills[index];
                  final isSelected = cat == _controller.selectedCategory.value;
                  return GestureDetector(
                    onTap: () => _controller.loadProducts(category: cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? _primaryRed : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? _primaryRed
                              : const Color(0xFFD8E0E8),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: Responsive.sp(13.5),
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : _navy,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Product List
          Expanded(
            child: Obx(() {
              final filtered = _controller.filteredProducts;
              if (_controller.isLoadingProducts.value && filtered.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                  child: const AppLoadingSkeleton(itemCount: 3),
                );
              }
              if (filtered.isEmpty) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                  child: AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    subtitle: 'Try another search term or reset category.',
                    actionLabel: 'Show All Products',
                    onAction: () => _controller.loadProducts(
                      query: '',
                      category: 'All',
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                color: _primaryRed,
                onRefresh: () => _controller.loadProducts(),
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.w(18),
                    0,
                    Responsive.w(18),
                    Responsive.h(24),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return GestureDetector(
                      onTap: () => Get.toNamed(
                        AppRoutes.productDetail,
                        arguments: item,
                      ),
                  child: Container(
                    margin: EdgeInsets.only(bottom: Responsive.h(14)),
                  padding: EdgeInsets.all(Responsive.w(14)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Responsive.r(18)),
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
                        width: Responsive.w(72),
                        height: Responsive.h(76),
                        decoration: BoxDecoration(
                          color: (item['color'] as Color).withValues(
                            alpha: 0.14,
                          ),
                          borderRadius: BorderRadius.circular(Responsive.r(12)),
                        ),
                        child: AppNetworkImage(
                          imageUrl: item['imageUrl']?.toString(),
                          fallbackIcon: Icons.inventory_2_rounded,
                          fallbackColor: item['color'] as Color,
                          iconSize: Responsive.w(36),
                          borderRadius: BorderRadius.circular(Responsive.r(12)),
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
                            const SizedBox(height: 2),
                            Text(
                              item['weight'] as String,
                              style: TextStyle(
                                fontSize: Responsive.sp(13.5),
                                color: const Color(0xFF6B7B8C),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  item['price'] as String,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(17),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                                Text(
                                  item['mrp'] as String,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13.5),
                                    color: const Color(0xFF8C9AA8),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _green,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['off'] as String,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: Responsive.sp(11),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Red Circular '+' Button
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${item['name']} added!'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _primaryRed, width: 1.8),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: _primaryRed,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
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
