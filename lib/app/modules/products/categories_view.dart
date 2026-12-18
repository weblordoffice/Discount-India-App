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

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  static const Color _navy = Color(0xFF0A2240);

  String _query = '';

  ProductsController get _controller => Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : Get.put(ProductsController());

  @override
  void initState() {
    super.initState();
    _controller.loadCategories();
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
          // 1. Top AppBar Row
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
                    'Categories',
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

          // 2. Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
            child: Container(
              height: Responsive.h(48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Responsive.r(24)),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF7A8B9C),
                    fontSize: Responsive.sp(14.5),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5A6B7C),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),

          SizedBox(height: Responsive.h(18)),

          // 3. 3x3 Category Grid
          Expanded(
            child: Obx(() {
              final filtered = _controller.categories
                  .where(
                    (c) => (c['title'] as String)
                        .toLowerCase()
                        .contains(_query.toLowerCase()),
                  )
                  .toList();
              if (_controller.isLoadingCategories.value && filtered.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                  child: const AppLoadingSkeleton(itemCount: 3),
                );
              }
              if (filtered.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                  child: AppEmptyState(
                    icon: Icons.category_outlined,
                    title: 'No matching categories',
                    subtitle: 'Try a different category keyword.',
                    actionLabel: 'Clear Search',
                    onAction: () => setState(() => _query = ''),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _controller.loadCategories,
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.w(18),
                    0,
                    Responsive.w(18),
                    Responsive.h(24),
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isMobile(context) ? 3 : 4,
                    crossAxisSpacing: Responsive.w(12),
                    mainAxisSpacing: Responsive.h(14),
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final color = item['color'] as Color;
                    return InkWell(
                      onTap: () => Get.toNamed(
                        AppRoutes.products,
                        arguments: {
                          'category': (item['title'] as String).replaceAll(
                            '\n',
                            ' ',
                          ),
                        },
                      ),
                      borderRadius: BorderRadius.circular(Responsive.r(18)),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(8),
                          vertical: Responsive.h(12),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.07),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: Responsive.w(50),
                              height: Responsive.w(50),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: AppNetworkImage(
                                imageUrl: item['imageUrl']?.toString(),
                                fallbackIcon: item['icon'] as IconData,
                                fallbackColor: color,
                                iconSize: Responsive.w(26),
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            SizedBox(height: Responsive.h(8)),
                            Text(
                              item['title'] as String,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Responsive.sp(12),
                                fontWeight: FontWeight.w700,
                                color: _navy,
                                height: 1.15,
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
