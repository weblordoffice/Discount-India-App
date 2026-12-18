// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'notifications_controller.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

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
    final controller = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 3,
        onTap: _handleNavTap,
      ),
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
                    'Notifications',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Mark all read',
                  onPressed: controller.markAllRead,
                  icon: Icon(
                    Icons.done_all_rounded,
                    color: _navy,
                    size: Responsive.w(23),
                  ),
                ),
                IconButton(
                  tooltip: 'Clear all',
                  onPressed: controller.clearAll,
                  icon: Icon(
                    Icons.delete_sweep_outlined,
                    color: _primaryRed,
                    size: Responsive.w(23),
                  ),
                ),
              ],
            ),
          ),

          // 2. Filter Pills
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
            child: Obx(() {
              final tabs = [
                ('All', 'All (${controller.notifications.length})'),
                ('Offers', 'Offers (${controller.offersCount})'),
                ('Updates', 'Updates (${controller.updatesCount})'),
              ];
              return Row(
                children: tabs.map((t) {
                  final key = t.$1;
                  final label = t.$2;
                  final isSelected = key == controller.selectedTab.value;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => controller.setTab(key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: Responsive.h(38),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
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
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(13),
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : _navy,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Notification Rows White Card
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshNotifications,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(18),
                  0,
                  Responsive.w(18),
                  Responsive.h(24),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Obx(() {
                      if (controller.isLoading.value &&
                          controller.notifications.isEmpty) {
                        return const AppLoadingSkeleton();
                      }
                      final filtered = controller.filteredNotifications;
                      if (filtered.isEmpty) {
                        return const AppEmptyState(
                          icon: Icons.notifications_none_rounded,
                          title: 'No notifications',
                          subtitle: 'You are all caught up!',
                        );
                      }
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.07),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 72,
                            color: Color(0xFFEDF1F5),
                          ),
                          itemBuilder: (context, index) {
                            final n = filtered[index];
                            final isUnread = n['read'] != true;
                            final itemKey =
                                '${n['id']}_${n['title']}_$index';
                            return Dismissible(
                              key: ValueKey(itemKey),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                color: _primaryRed,
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              onDismissed: (_) =>
                                  controller.deleteNotification(n),
                              child: InkWell(
                                onTap: () => controller.markAsRead(n),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(20)),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.w(16),
                                    vertical: Responsive.h(14),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: n['color'] as Color,
                                        child: Icon(
                                          n['icon'] as IconData,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                      ),
                                      SizedBox(width: Responsive.w(14)),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    n['title'] as String,
                                                    style: TextStyle(
                                                      fontSize:
                                                          Responsive.sp(15),
                                                      fontWeight: isUnread
                                                          ? FontWeight.w800
                                                          : FontWeight.w600,
                                                      color: _navy,
                                                      height: 1.2,
                                                    ),
                                                  ),
                                                ),
                                                if (isUnread)
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    margin:
                                                        const EdgeInsets.only(
                                                      left: 6,
                                                    ),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: _primaryRed,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              n['sub'] as String,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(13),
                                                color:
                                                    const Color(0xFF5A6B7C),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            n['time'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(12),
                                              color: const Color(0xFF7A8B9C),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right_rounded,
                                            size: 17,
                                            color: Color(0xFF8C9AA8),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }),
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
