import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../main/customer_main_controller.dart';

/// Screen 35: Customer Notifications (Blue Theme).
class CustomerNotificationsView extends GetView<CustomerMainController> {
  const CustomerNotificationsView({super.key});

  static const _items = [
    (
      'Flat 10% Cashback on Electronics',
      'Shop now and save more!',
      '2m ago',
      'Offers',
      Icons.percent_rounded,
      Color(0xFF2563EB),
    ),
    (
      'Your bill of ₹750 is confirmed',
      'View receipt',
      '1h ago',
      'Updates',
      Icons.check_circle_rounded,
      Color(0xFF16A34A),
    ),
    (
      'Reminder: Milk is low!',
      'Restock your milk soon.',
      '2h ago',
      'Updates',
      Icons.notifications_active_rounded,
      Color(0xFF1D4ED8),
    ),
    (
      'Weekend Special Offer',
      'Get 15% OFF on groceries',
      '1d ago',
      'Offers',
      Icons.card_giftcard_rounded,
      Color(0xFF7C3AED),
    ),
    (
      'New Store Nearby',
      'FreshMart is now live!',
      '1d ago',
      'Offers',
      Icons.campaign_rounded,
      Color(0xFFEA580C),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    const tabs = [
      ('All', 'All (5)'),
      ('Offers', 'Offers (3)'),
      ('Updates', 'Updates (2)'),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.horizontalPadding,
                  vertical: 8,
                ),
                child: Obx(() {
                  final active = controller.notificationFilter.value;
                  return Row(
                    children: tabs.map((t) {
                      final selected = t.$1 == active;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            onTap: () =>
                                controller.notificationFilter.value = t.$1,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  t.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ),
              SizedBox(height: r.h(8)),

              Expanded(
                child: Obx(() {
                  final filter = controller.notificationFilter.value;
                  final filtered = filter == 'All'
                      ? _items
                      : _items.where((e) => e.$4 == filter).toList();

                  return ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: 4,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: item.$6.withValues(alpha: 0.14),
                              child: Icon(item.$5, color: item.$6, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.$1,
                                    style: TextStyle(
                                      fontSize: r.sp(14),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.$2,
                                    style: TextStyle(
                                      fontSize: r.sp(12.5),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.$3,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
