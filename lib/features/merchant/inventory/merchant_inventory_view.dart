import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../auth/merchant_login_view.dart';
import '../data/merchant_mock_data.dart';
import '../merchant_controller.dart';

/// Screen 12: Inventory / Product List (Blue Theme).
class MerchantInventoryView extends GetView<MerchantController> {
  const MerchantInventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Inventory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.merchantBarcodeScan),
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: 'Scan Barcode',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.horizontalPadding,
                  4,
                  r.horizontalPadding,
                  r.h(12),
                ),
                child: CustomTextField(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onChanged: (v) => controller.inventoryQuery.value = v,
                ),
              ),

              // Blue Category Chips
              SizedBox(
                height: 40,
                child: Obx(() {
                  final active = controller.inventoryCategory.value;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                    ),
                    itemCount: MerchantMockData.inventoryCategories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = MerchantMockData.inventoryCategories[index];
                      final selected = cat == active;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) =>
                            controller.inventoryCategory.value = cat,
                        selectedColor: AppColors.merchantGreen,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: selected
                              ? AppColors.merchantGreen
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        showCheckmark: false,
                      );
                    },
                  );
                }),
              ),
              SizedBox(height: r.h(12)),

              Expanded(
                child: Obx(() {
                  final items = controller.filteredProducts;
                  return ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: 4,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return InkWell(
                        onTap: () => Get.toNamed(
                          AppRoutes.merchantBarcodeScan,
                          arguments: item,
                        ),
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
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.merchantCardStart,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.accentColor,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: r.sp(14.5),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Stock: ${item.stock}',
                                      style: TextStyle(
                                        fontSize: r.sp(12.5),
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.merchantGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${item.price}',
                                style: TextStyle(
                                  fontSize: r.sp(15),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              Padding(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: CustomButton(
                  label: 'Update Stock',
                  gradient: merchantGreenGradient,
                  onPressed: () => Get.toNamed(AppRoutes.merchantBarcodeScan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
