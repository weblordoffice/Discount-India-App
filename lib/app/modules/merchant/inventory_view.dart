// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'merchant_inventory_controller.dart';

/// Merchant inventory management screen with search, category filter, and price update.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantInventoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantInventoryController>()
        ? Get.find<MerchantInventoryController>()
        : Get.put(MerchantInventoryController());
  }

  Future<void> _openBarcodePriceUpdate({
    required Map<String, dynamic> item,
  }) async {
    final id = (item['id'] ?? item['_id'] ?? '').toString();
    final name = (item['name'] ?? item['title'] ?? 'Product').toString();
    final price =
        (item['price'] ?? item['mrp'] ?? item['sellingPrice'] ?? 0) as num;
    final stock = (item['stock'] as num?)?.toInt();

    await Get.toNamed<dynamic>(
      AppRoutes.barcodePriceUpdate,
      arguments: {
        if (id.isNotEmpty) 'productId': id,
        'productName': name,
        'currentPrice': price.toInt(),
        'stock': ?stock,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.22,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.sp(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Inventory',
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
                  onPressed: () => Get.toNamed(AppRoutes.barcodePriceUpdate),
                  icon: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: _navy,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          // 2. Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            child: Container(
              height: Responsive.h(48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: _controller.setSearchQuery,
                style: TextStyle(fontSize: Responsive.sp(14), color: _navy),
                decoration: InputDecoration(
                  hintText: 'Search products in store...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF7A8B9C),
                    fontSize: Responsive.sp(14),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5A6B7C),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: Responsive.h(13),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: Responsive.h(12)),

          // 3. Category Pills
          SizedBox(
            height: Responsive.h(38),
            child: Obx(
              () => ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                scrollDirection: Axis.horizontal,
                itemCount: _controller.categories.length,
                separatorBuilder: (_, _) => SizedBox(width: Responsive.w(8)),
                itemBuilder: (context, index) {
                  final cat = _controller.categories[index];
                  final isSelected = cat == _controller.selectedCategory.value;
                  return GestureDetector(
                    onTap: () => _controller.setCategory(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(18),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? _primaryRed : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? _primaryRed
                              : const Color(0xFFD5DEE7),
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

          SizedBox(height: Responsive.h(14)),

          // 4. Inventory Product List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadProducts,
              child: Obx(() {
                if (_controller.isLoading.value &&
                    _controller.products.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: const [AppLoadingSkeleton(itemCount: 4)],
                  );
                }

                if (_controller.products.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: [
                      SizedBox(height: Responsive.h(60)),
                      AppEmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: _controller.errorMessage.value.isNotEmpty
                            ? _controller.errorMessage.value
                            : 'No products found',
                        subtitle: 'Try another search or pull down to refresh',
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    0,
                    horizontalPad,
                    Responsive.h(16),
                  ),
                  itemCount: _controller.products.length,
                  itemBuilder: (context, index) {
                    final item = _controller.products[index];
                    final name =
                        (item['name'] ?? item['title'] ?? 'Product').toString();
                    final price =
                        (item['price'] ?? item['mrp'] ?? item['sellingPrice'] ?? 0)
                            as num;
                    final stock = item['stock'];
                    final imageUrl = AppNetworkImage.extractUrl(item);

                    return InkWell(
                      onTap: () => _openBarcodePriceUpdate(item: item),
                      borderRadius: BorderRadius.circular(Responsive.r(18)),
                      child: Container(
                        margin: EdgeInsets.only(bottom: Responsive.h(12)),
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
                              width: Responsive.w(52),
                              height: Responsive.w(52),
                              decoration: BoxDecoration(
                                color: _primaryRed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  Responsive.r(12),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: imageUrl.isNotEmpty
                                  ? AppNetworkImage(
                                      imageUrl: imageUrl,
                                      width: Responsive.w(52),
                                      height: Responsive.w(52),
                                      fit: BoxFit.cover,
                                      fallbackIcon: Icons.inventory_2_rounded,
                                      fallbackColor: _primaryRed,
                                    )
                                  : Icon(
                                      Icons.inventory_2_rounded,
                                      color: _primaryRed,
                                      size: Responsive.sp(27),
                                    ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.h(3)),
                                  Text(
                                    stock != null
                                        ? 'Stock: $stock'
                                        : (item['category'] ?? 'In Catalog')
                                            .toString(),
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      fontWeight: FontWeight.w700,
                                      color: stock != null
                                          ? _green
                                          : const Color(0xFF5A6B7C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${price % 1 == 0 ? price.toInt() : price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: Responsive.sp(17.5),
                                fontWeight: FontWeight.w900,
                                color: _navy,
                              ),
                            ),
                            SizedBox(width: Responsive.w(4)),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF8C9AA8),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),

          // 5. Sticky Bottom Refresh / Sync Stock CTA
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(18),
              ),
              child: SizedBox(
                width: double.infinity,
                height: Responsive.h(54),
                child: ElevatedButton(
                  onPressed: () async {
                    await _controller.loadProducts();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Inventory synced successfully!'),
                        backgroundColor: _green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shadowColor: _primaryRed.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                    ),
                  ),
                  child: Text(
                    'Sync Inventory',
                    style: TextStyle(
                      fontSize: Responsive.sp(17),
                      fontWeight: FontWeight.w800,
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
