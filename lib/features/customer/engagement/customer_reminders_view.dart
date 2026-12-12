import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../main/customer_main_controller.dart';

/// Screen 31: Reminders List (Blue Theme).
class CustomerRemindersView extends GetView<CustomerMainController> {
  const CustomerRemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Reminders',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.customerNotifications),
            icon: const Icon(Icons.notifications_none_rounded),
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
                  final active = controller.reminderFilter.value;
                  final allCount = controller.reminders.length;
                  final activeCount =
                      controller.reminders.where((e) => e.isActive).length;
                  final pausedCount = allCount - activeCount;

                  final tabs = [
                    ('All', 'All ($allCount)'),
                    ('Active', 'Active ($activeCount)'),
                    ('Paused', 'Paused ($pausedCount)'),
                  ];

                  return Row(
                    children: tabs.map((t) {
                      final selected = t.$1 == active;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            onTap: () => controller.reminderFilter.value = t.$1,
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
                  final items = controller.filteredReminders;
                  return ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: 4,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => SizedBox(height: r.h(12)),
                    itemBuilder: (context, index) {
                      final rem = items[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF5FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: AppColors.primary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rem.productName,
                                    style: TextStyle(
                                      fontSize: r.sp(15),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Restock when quantity falls below ${rem.threshold}',
                                    style: TextStyle(
                                      fontSize: r.sp(12),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    rem.dateText,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Switch.adaptive(
                                  value: rem.isActive,
                                  activeThumbColor: AppColors.success,
                                  onChanged: (v) =>
                                      controller.toggleReminder(rem.id, v),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: rem.isActive
                                        ? const Color(0xFFDCFCE7)
                                        : AppColors.surfaceSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    rem.isActive ? 'Active' : 'Paused',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: rem.isActive
                                          ? AppColors.merchantGreen
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),

              Padding(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: CustomButton(
                  label: 'Add Reminder',
                  leadingIcon: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Get.toNamed(AppRoutes.customerAddReminder),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
