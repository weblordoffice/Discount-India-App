// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';
import 'merchant_ads_controller.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant notifications center with category tabs and mark-all-as-read action.
class MerchantNotificationsScreen extends StatefulWidget {
  const MerchantNotificationsScreen({super.key});

  @override
  State<MerchantNotificationsScreen> createState() =>
      _MerchantNotificationsScreenState();
}

class _MerchantNotificationsScreenState
    extends State<MerchantNotificationsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);
  static const String _readIdsKey = 'merchant_read_notification_ids';

  String _selectedTab = 'All';
  final List<String> _tabs = const ['All', 'Offers', 'Orders', 'System'];
  final Set<String> _readIds = <String>{};

  late final MerchantDashboardController _dashController;
  late final MerchantAdsController _adsController;

  @override
  void initState() {
    super.initState();
    _dashController = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());
    _adsController = Get.isRegistered<MerchantAdsController>()
        ? Get.find<MerchantAdsController>()
        : Get.put(MerchantAdsController());
    _loadReadIds();
  }

  void _loadReadIds() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final raw = box.read<dynamic>(_readIdsKey);
      if (raw is List) {
        _readIds.addAll(raw.map((e) => e.toString()));
      }
    } catch (_) {}
  }

  void _saveReadIds() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      box.write(_readIdsKey, _readIds.toList());
    } catch (_) {}
  }

  List<Map<String, dynamic>> _buildNotifications() {
    final list = <Map<String, dynamic>>[];

    for (final order in _dashController.recentOrders) {
      final id = (order['orderId'] ?? order['id'] ?? '').toString();
      final customer = (order['customer'] ?? 'Customer').toString();
      final amount = (order['amount'] ?? '').toString();
      final status = (order['status'] ?? 'New').toString();
      final key = 'order_${id}_$status';
      list.add({
        'id': key,
        'title': 'Order $id ($status)',
        'subtitle': '$customer • $amount',
        'time': (order['time'] ?? 'Recent').toString(),
        'type': 'Orders',
        'icon': Icons.local_shipping_rounded,
        'color': const Color(0xFF1976D2),
        'isRead': _readIds.contains(key),
        'route': AppRoutes.deliveryOrders,
      });
    }

    for (final ad in _adsController.campaigns) {
      final title = (ad['title'] ?? 'Ad Campaign').toString();
      final offer = (ad['offer'] ?? ad['description'] ?? '').toString();
      final key = 'ad_$title';
      list.add({
        'id': key,
        'title': title,
        'subtitle': offer.isNotEmpty ? offer : 'Ad campaign update',
        'time': 'Active',
        'type': 'Offers',
        'icon': Icons.campaign_rounded,
        'color': _green,
        'isRead': _readIds.contains(key),
        'route': AppRoutes.adCampaigns,
      });
    }

    if (_dashController.storeName.value.isNotEmpty) {
      const sysKey = 'system_store_ready';
      list.add({
        'id': sysKey,
        'title': 'Store Synced',
        'subtitle': '${_dashController.storeName.value} is active on Discount India.',
        'time': 'Today',
        'type': 'System',
        'icon': Icons.verified_rounded,
        'color': const Color(0xFFF9A825),
        'isRead': _readIds.contains(sysKey),
        'route': AppRoutes.storeProfile,
      });
    }

    return list;
  }

  Future<void> _refresh() async {
    await Future.wait([
      _dashController.loadAnalytics(),
      _adsController.loadCampaigns(),
    ]);
  }

  void _markAllAsRead(List<Map<String, dynamic>> items) {
    setState(() {
      for (final n in items) {
        _readIds.add(n['id'].toString());
      }
      _saveReadIds();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: _green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.22,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 4),
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.h(12),
              Responsive.w(12),
              Responsive.h(10),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back<void>(),
                  child: const CircleAvatar(
                    radius: 19,
                    backgroundColor: _navy,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Notifications',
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
                  onPressed: () => Get.toNamed(AppRoutes.storeProfile),
                  icon: Icon(
                    Icons.settings_rounded,
                    color: _navy,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          // 2. 4-Pill Filter Row
          SizedBox(
            height: Responsive.h(38),
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              separatorBuilder: (_, _) => SizedBox(width: Responsive.w(8)),
              itemBuilder: (context, index) {
                final tab = _tabs[index];
                final isSelected = tab == _selectedTab;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTab = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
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
                      tab,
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

          SizedBox(height: Responsive.h(14)),

          // 3. Notifications Card + Mark All as Read Button
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: Obx(() {
                final allItems = _buildNotifications();
                final filtered = _selectedTab == 'All'
                    ? allItems
                    : allItems.where((n) => n['type'] == _selectedTab).toList();

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    0,
                    horizontalPad,
                    Responsive.h(24),
                  ),
                  child: ResponsiveContainer(
                    child: Column(
                      children: [
                        if (filtered.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: Responsive.h(48),
                            ),
                            child: AppEmptyState(
                              icon: Icons.notifications_none_rounded,
                              title:
                                  'No ${_selectedTab.toLowerCase()} notifications',
                              subtitle: 'Pull down to refresh alerts',
                            ),
                          )
                        else ...[
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(20),
                              ),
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
                                final item = filtered[index];
                                final isRead = item['isRead'] as bool;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _readIds.add(item['id'].toString());
                                      _saveReadIds();
                                    });
                                    final route = item['route'] as String?;
                                    if (route != null) {
                                      Get.toNamed(route);
                                    }
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: Responsive.w(14),
                                      vertical: Responsive.h(13),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: Responsive.r(21),
                                          backgroundColor:
                                              item['color'] as Color,
                                          child: Icon(
                                            item['icon'] as IconData,
                                            color: Colors.white,
                                            size: Responsive.sp(21),
                                          ),
                                        ),
                                        SizedBox(width: Responsive.w(12)),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item['title'] as String,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize:
                                                            Responsive.sp(15),
                                                        fontWeight: isRead
                                                            ? FontWeight.w600
                                                            : FontWeight.w800,
                                                        color: _navy,
                                                      ),
                                                    ),
                                                  ),
                                                  if (!isRead)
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
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                    ),
                                                ],
                                              ),
                                              SizedBox(height: Responsive.h(3)),
                                              Text(
                                                item['subtitle'] as String,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: Responsive.sp(13),
                                                  color: const Color(
                                                    0xFF5A6B7C,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: Responsive.w(6)),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              item['time'] as String,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(12),
                                                color: const Color(0xFF7A8B9C),
                                              ),
                                            ),
                                            Icon(
                                              Icons.chevron_right_rounded,
                                              size: Responsive.sp(18),
                                              color: const Color(0xFF8C9AA8),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: Responsive.h(18)),
                          SizedBox(
                            height: Responsive.h(46),
                            child: OutlinedButton.icon(
                              onPressed: () => _markAllAsRead(allItems),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _primaryRed,
                                side: const BorderSide(
                                  color: _primaryRed,
                                  width: 1.6,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(26),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              icon: Icon(
                                Icons.notifications_active_rounded,
                                size: Responsive.sp(19),
                              ),
                              label: Text(
                                'Mark All as Read',
                                style: TextStyle(
                                  fontSize: Responsive.sp(15),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
