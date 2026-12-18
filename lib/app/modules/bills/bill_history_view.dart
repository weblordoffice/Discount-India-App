// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'bills_controller.dart';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  State<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  final List<String> _tabs = ['All', 'Completed', 'Pending'];

  BillsController get _controller => Get.isRegistered<BillsController>()
      ? Get.find<BillsController>()
      : Get.put(BillsController());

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
                    'Bill History',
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
                    const order = ['All', 'Completed', 'Pending'];
                    final nextIdx =
                        (order.indexOf(_controller.selectedTab.value) + 1) %
                            order.length;
                    _controller.selectedTab.value = order[nextIdx];
                  },
                  icon: Icon(
                    Icons.filter_alt_outlined,
                    color: _navy,
                    size: Responsive.w(24),
                  ),
                ),
              ],
            ),
          ),

          // 2. Filter Pills
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
            child: Obx(
              () => Row(
                children: _tabs.map((tab) {
                  final isSelected = tab == _controller.selectedTab.value;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _controller.selectedTab.value = tab,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: Responsive.h(40),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? _primaryRed : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isSelected
                                ? _primaryRed
                                : const Color(0xFFD5DEE7),
                          ),
                        ),
                        child: Text(
                          tab,
                          style: TextStyle(
                            fontSize: Responsive.sp(13.5),
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : _navy,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Bill Cards List
          Expanded(
            child: Obx(() {
              final filtered = _controller.filteredBills;
              if (filtered.isEmpty) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                  child: AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No bills found',
                    subtitle: 'No bills match the selected filter.',
                    actionLabel: 'Show All Bills',
                    onAction: () => _controller.selectedTab.value = 'All',
                  ),
                );
              }
              return RefreshIndicator(
                color: _primaryRed,
                onRefresh: _controller.refreshBills,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.w(18),
                    0,
                    Responsive.w(18),
                    Responsive.h(24),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final bill = filtered[index];
                      final color = bill['color'] as Color;
                      return Container(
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
                              width: Responsive.w(56),
                              height: Responsive.w(56),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                                border: Border.all(
                                  color: color.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Icon(
                                bill['icon'] as IconData,
                                color: color,
                                size: Responsive.w(28),
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bill['store'] as String,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    bill['amount'] as String,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(17.5),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    bill['date'] as String,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12.5),
                                      color: const Color(0xFF6B7B8C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6F7EA),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    bill['status'] as String,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12),
                                      fontWeight: FontWeight.w800,
                                      color: _green,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => Get.toNamed(
                                    AppRoutes.digitalReceipt,
                                    arguments: {
                                      'storeName': bill['store'] as String,
                                      'amount': bill['amount'] as String,
                                      'billNo': bill['billNo'] as String,
                                      'itemsCount': bill['items'] as String,
                                      'dateTime': '${bill['date']} • 02:15 PM',
                                    },
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          fontWeight: FontWeight.w800,
                                          color: _navy,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 15,
                                        color: _navy,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
