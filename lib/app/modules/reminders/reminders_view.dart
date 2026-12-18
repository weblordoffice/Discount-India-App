// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'reminders_controller.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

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
    final controller = Get.isRegistered<RemindersController>()
        ? Get.find<RemindersController>()
        : Get.put(RemindersController());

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
                    'Reminders',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Get.toNamed(AppRoutes.notifications),
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: _navy,
                    size: Responsive.w(25),
                  ),
                ),
              ],
            ),
          ),

          // 2. Filter Pills
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
            child: Obx(() {
              final filterTabs = [
                ('All', 'All (${controller.reminders.length})'),
                ('Active', 'Active (${controller.activeCount})'),
                ('Paused', 'Paused (${controller.pausedCount})'),
              ];
              return Row(
                children: filterTabs.map((tab) {
                  final key = tab.$1;
                  final label = tab.$2;
                  final isSelected = key == controller.selectedFilter.value;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => controller.setFilter(key),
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

          SizedBox(height: Responsive.h(14)),

          // 3. Reminder Cards + Add Reminder Button
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.reminders.isEmpty) {
                    return const AppLoadingSkeleton(itemCount: 3);
                  }
                  final filtered = controller.filteredReminders;
                  return RefreshIndicator(
                    onRefresh: controller.loadReminders,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        Responsive.w(18),
                        0,
                        Responsive.w(18),
                        Responsive.h(24),
                      ),
                      child: Column(
                        children: [
                        if (filtered.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: AppEmptyState(
                              icon: Icons.notifications_off_outlined,
                              title: 'No reminders found',
                              subtitle: 'Tap Add Reminder below to create one',
                            ),
                          )
                        else
                          ...filtered.map((rem) {
                            final idx = controller.reminders.indexOf(rem);
                            final isActive = rem['active'] == true;
                            final color = rem['color'] as Color;
                            return Container(
                              margin: EdgeInsets.only(bottom: Responsive.h(12)),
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
                                    width: Responsive.w(62),
                                    height: Responsive.h(68),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(14),
                                      ),
                                    ),
                                    child: Icon(
                                      rem['icon'] as IconData,
                                      color: color,
                                      size: Responsive.w(34),
                                    ),
                                  ),
                                  SizedBox(width: Responsive.w(12)),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rem['title'] as String,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(16),
                                            fontWeight: FontWeight.w800,
                                            color: _navy,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          rem['subtitle'] as String,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(12.5),
                                            color: const Color(0xFF5A6B7C),
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today_outlined,
                                              size: 13,
                                              color: Color(0xFF6B7B8C),
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                rem['date'] as String,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: Responsive.sp(12),
                                                  color:
                                                      const Color(0xFF6B7B8C),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Switch(
                                        value: isActive,
                                        activeThumbColor: Colors.white,
                                        activeTrackColor: _green,
                                        onChanged: (val) => controller
                                            .toggleReminder(idx, val),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? const Color(0xFFE6F7EA)
                                              : const Color(0xFFECEFF1),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          isActive ? 'Active' : 'Paused',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(11.5),
                                            fontWeight: FontWeight.w700,
                                            color: isActive
                                                ? _green
                                                : const Color(0xFF607D8B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),

                        const SizedBox(height: 6),

                        // + Add Reminder Red CTA Button
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.h(52),
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                Get.toNamed<void>(AppRoutes.addReminder),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: _primaryRed.withValues(alpha: 0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                            ),
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 22,
                            ),
                            label: Text(
                              'Add Reminder',
                              style: TextStyle(
                                fontSize: Responsive.sp(16.5),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
