// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';
import '../notifications/notifications_controller.dart';
import 'merchant_dashboard_controller.dart';

/// Main Merchant partner dashboard shown after store login or registration.
class MerchantDashboardScreen extends StatefulWidget {
  final String ownerName;

  const MerchantDashboardScreen({super.key, this.ownerName = 'Merchant'});

  @override
  State<MerchantDashboardScreen> createState() =>
      _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  MerchantDashboardController get _controller =>
      Get.isRegistered<MerchantDashboardController>()
          ? Get.find<MerchantDashboardController>()
          : Get.put(MerchantDashboardController());

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      final owner = args['ownerName']?.toString().trim() ?? '';
      final store = args['storeName']?.toString().trim() ?? '';
      if (owner.isNotEmpty) _controller.ownerName.value = owner;
      if (store.isNotEmpty) _controller.storeName.value = store;
    } else if (widget.ownerName != 'Merchant') {
      _controller.ownerName.value = widget.ownerName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.24,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 0),
      body: RefreshIndicator(
        onRefresh: _controller.loadAnalytics,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            Responsive.h(12),
            horizontalPad,
            Responsive.h(24),
          ),
          child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Bar
              Row(
                children: [
                  CircleAvatar(
                    radius: Responsive.r(22),
                    backgroundColor: _primaryRed.withValues(alpha: 0.12),
                    child: Icon(
                      Icons.storefront_rounded,
                      color: _primaryRed,
                      size: Responsive.sp(24),
                    ),
                  ),
                  SizedBox(width: Responsive.w(12)),
                  Expanded(
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${_controller.ownerName.value}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Responsive.sp(18),
                              fontWeight: FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                          SizedBox(height: Responsive.h(2)),
                          Text(
                            _controller.storeName.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Responsive.sp(12.5),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5A6B7C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Obx(() {
                    final unread =
                        Get.isRegistered<NotificationsController>()
                            ? Get.find<NotificationsController>()
                                .unreadCount
                                .value
                            : 0;
                    return Stack(
                      children: [
                        IconButton(
                          onPressed: () =>
                              Get.toNamed(AppRoutes.merchantNotifications),
                          icon: Icon(
                            Icons.notifications_none_rounded,
                            color: _navy,
                            size: Responsive.sp(26),
                          ),
                        ),
                        if (unread > 0)
                          Positioned(
                            right: 11,
                            top: 11,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: _primaryRed,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ),

              SizedBox(height: Responsive.h(16)),

              // 2. Today's Sales Summary Card
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.merchantAnalytics),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Responsive.w(18)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0A2240), Color(0xFF173B6B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(Responsive.r(20)),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Today's Sales",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(14),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                            if (_controller.growthLabel.value.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(10),
                                  vertical: Responsive.h(4),
                                ),
                                decoration: BoxDecoration(
                                  color: _green.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _controller.growthLabel.value,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(11),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF7CF29C),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: Responsive.h(8)),
                        Text(
                          _controller.todaySales.value,
                          style: TextStyle(
                            fontSize: Responsive.sp(30),
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: Responsive.h(12)),
                        Row(
                          children: [
                            Flexible(
                              child: _salesStatPill(
                                label: 'Orders',
                                value: _controller.todayOrdersCount.value,
                                icon: Icons.shopping_bag_outlined,
                              ),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Flexible(
                              child: _salesStatPill(
                                label: 'Customers',
                                value: _controller.todayCustomersCount.value,
                                icon: Icons.people_outline_rounded,
                              ),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white70,
                              size: Responsive.sp(16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: Responsive.h(20)),

              // 3. Quick Actions
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: Responsive.sp(17),
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              SizedBox(height: Responsive.h(12)),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: Responsive.w(12),
                mainAxisSpacing: Responsive.h(12),
                childAspectRatio: MediaQuery.sizeOf(context).width < 380
                    ? 1.22
                    : 1.45,
                children: [
                  _quickActionCard(
                    title: 'Create Bill',
                    subtitle: 'Generate & cashback',
                    icon: Icons.receipt_long_rounded,
                    color: _primaryRed,
                    onTap: () => Get.toNamed(AppRoutes.createBill),
                  ),
                  _quickActionCard(
                    title: 'Upload Products',
                    subtitle: 'Manage inventory',
                    icon: Icons.inventory_2_rounded,
                    color: const Color(0xFF1565C0),
                    onTap: () => Get.toNamed(AppRoutes.inventory),
                  ),
                  _quickActionCard(
                    title: 'Store QR Code',
                    subtitle: 'Accept quick scans',
                    icon: Icons.qr_code_2_rounded,
                    color: _green,
                    onTap: () => Get.toNamed(AppRoutes.myStoreQr),
                  ),
                  _quickActionCard(
                    title: 'Sales Analytics',
                    subtitle: 'View revenue trends',
                    icon: Icons.insights_rounded,
                    color: const Color(0xFFEF6C00),
                    onTap: () => Get.toNamed(AppRoutes.merchantAnalytics),
                  ),
                  _quickActionCard(
                    title: 'Delivery Orders',
                    subtitle: 'Track & update',
                    icon: Icons.delivery_dining_rounded,
                    color: const Color(0xFF00897B),
                    onTap: () => Get.toNamed(AppRoutes.deliveryOrders),
                  ),
                  _quickActionCard(
                    title: 'Reservations',
                    subtitle: 'Store pickups',
                    icon: Icons.event_available_rounded,
                    color: const Color(0xFF5E35B1),
                    onTap: () => Get.toNamed(AppRoutes.merchantReservations),
                  ),
                  _quickActionCard(
                    title: 'Ad Campaigns',
                    subtitle: 'Promote offers',
                    icon: Icons.campaign_rounded,
                    color: const Color(0xFFD81B60),
                    onTap: () => Get.toNamed(AppRoutes.createAdCampaign),
                  ),
                  _quickActionCard(
                    title: 'Settlements',
                    subtitle: 'Ledger & withdraw',
                    icon: Icons.account_balance_wallet_rounded,
                    color: const Color(0xFF283593),
                    onTap: () => Get.toNamed(AppRoutes.settlementLedger),
                  ),
                ],
              ),

              SizedBox(height: Responsive.h(20)),

              // 4. Recent Orders
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent Orders',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Responsive.sp(17),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.merchantBills),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        fontSize: Responsive.sp(13),
                        fontWeight: FontWeight.w700,
                        color: _primaryRed,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.h(6)),
              Obx(() {
                if (_controller.isLoading.value &&
                    _controller.recentOrders.isEmpty) {
                  return const AppLoadingSkeleton(itemCount: 2);
                }
                if (_controller.recentOrders.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: _controller.errorMessage.value.isNotEmpty
                        ? _controller.errorMessage.value
                        : 'No recent orders yet',
                    subtitle: 'New customer orders will appear here',
                  );
                }
                return Column(
                  children: _controller.recentOrders.map((order) {
                    final rawStatus =
                        (order['status'] ?? 'Pending').toString().trim();
                    final lowerStatus = rawStatus.toLowerCase();
                    final isCompleted = lowerStatus == 'completed' ||
                        lowerStatus == 'delivered';
                    final rawAmount = (order['amount'] ?? '0').toString();
                    final displayAmount = rawAmount.startsWith('₹')
                        ? rawAmount
                        : '₹$rawAmount';
                    return GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.deliveryOrders),
                      child: Container(
                        margin: EdgeInsets.only(bottom: Responsive.h(10)),
                        padding: EdgeInsets.all(Responsive.w(14)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(16)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: Responsive.w(44),
                              height: Responsive.w(44),
                              decoration: BoxDecoration(
                                color: (isCompleted
                                        ? _green
                                        : const Color(0xFFEF6C00))
                                    .withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(12)),
                              ),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                color: isCompleted
                                    ? _green
                                    : const Color(0xFFEF6C00),
                                size: Responsive.sp(22),
                              ),
                            ),
                            SizedBox(width: Responsive.w(12)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${order['customer'] ?? 'Customer'} • ${order['orderId'] ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14),
                                      fontWeight: FontWeight.w700,
                                      color: _navy,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.h(2)),
                                  Text(
                                    (order['items'] ?? '').toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12),
                                      color: const Color(0xFF5A6B7C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  displayAmount,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(2)),
                                Text(
                                  rawStatus,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(11.5),
                                    fontWeight: FontWeight.w700,
                                    color: isCompleted
                                        ? _green
                                        : const Color(0xFFEF6C00),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _salesStatPill({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.w(10),
        vertical: Responsive.h(6),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Responsive.r(10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: Responsive.sp(14)),
          SizedBox(width: Responsive.w(5)),
          Flexible(
            child: Text(
              '$value $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: Responsive.sp(11.5),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.r(16)),
      child: Container(
        padding: EdgeInsets.all(Responsive.w(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Responsive.r(16)),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(Responsive.w(7)),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Responsive.r(10)),
              ),
              child: Icon(icon, color: color, size: Responsive.sp(20)),
            ),
            SizedBox(height: Responsive.h(7)),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: Responsive.sp(13),
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: Responsive.sp(11),
                color: const Color(0xFF5A6B7C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
