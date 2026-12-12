import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../data/merchant_mock_data.dart';
import '../merchant_controller.dart';

/// Screen 14: Delivery Orders List (Blue Theme).
class MerchantDeliveryOrdersView extends GetView<MerchantController> {
  const MerchantDeliveryOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Delivery Orders',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              // Filter Tabs
              SizedBox(
                height: 44,
                child: Obx(() {
                  final active = controller.orderFilter.value;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                    ),
                    itemCount: MerchantMockData.orderStatuses.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = MerchantMockData.orderStatuses[index];
                      final selected = status == active;
                      final count = controller.orders
                          .where((o) => o.status == status)
                          .length;
                      final label = status == 'Pending'
                          ? 'Pending ($count)'
                          : status;

                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) =>
                            controller.orderFilter.value = status,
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
              SizedBox(height: r.h(14)),

              Expanded(
                child: Obx(() {
                  final list = controller.filteredOrders;
                  return ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                    ),
                    children: [
                      ...list.map(
                        (order) => Padding(
                          padding: EdgeInsets.only(bottom: r.h(12)),
                          child: _OrderCard(
                            order: order,
                            onTap: () => Get.toNamed(
                              AppRoutes.merchantOrderDetail,
                              arguments: order,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: r.h(20)),
                      // Bottom illustration block
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.merchantCardStart,
                              AppColors.merchantCardEnd,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.delivery_dining_rounded,
                                color: AppColors.merchantGreen,
                                size: 42,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Fast Delivery',
                              style: TextStyle(
                                fontSize: r.sp(16),
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Happy Customers',
                              style: TextStyle(
                                fontSize: r.sp(13),
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final DeliveryOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (order.status) {
      'Out for Delivery' => (
        const Color(0xFFDCFCE7),
        AppColors.merchantGreen,
      ),
      'Delivered' => (const Color(0xFFEFF5FF), AppColors.primary),
      _ => (const Color(0xFFFFEDD5), const Color(0xFFC2410C)),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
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
                  Text(
                    order.id,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    order.customerName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    order.dateTime,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${order.amount}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.merchantGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
