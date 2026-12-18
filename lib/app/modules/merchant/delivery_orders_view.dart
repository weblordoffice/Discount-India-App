// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'merchant_orders_controller.dart';

/// Merchant delivery orders list with status filter pills and order details navigation.
class DeliveryOrdersScreen extends StatefulWidget {
  const DeliveryOrdersScreen({super.key});

  @override
  State<DeliveryOrdersScreen> createState() => _DeliveryOrdersScreenState();
}

class _DeliveryOrdersScreenState extends State<DeliveryOrdersScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantOrdersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantOrdersController>()
        ? Get.find<MerchantOrdersController>()
        : Get.put(MerchantOrdersController());
    _controller.loadOrders();
  }

  Future<void> _openOrderDetails(Map<String, dynamic> order) async {
    await Get.toNamed<dynamic>(
      AppRoutes.merchantOrderDetails,
      arguments: order,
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
              Responsive.h(10),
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
                    'Delivery Orders',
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
                SizedBox(width: Responsive.w(48)),
              ],
            ),
          ),

          // 2. Status Filter Pills
          SizedBox(
            height: Responsive.h(40),
            child: Obx(() {
              final pendingCount = _controller.pendingOrdersCount;
              final tabs = [
                ('Pending', 'Pending ($pendingCount)'),
                ('Out for Delivery', 'Out for Delivery'),
                ('Delivered', 'Delivered'),
              ];
              return ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                scrollDirection: Axis.horizontal,
                itemCount: tabs.length,
                separatorBuilder: (_, _) => SizedBox(width: Responsive.w(8)),
                itemBuilder: (context, index) {
                  final key = tabs[index].$1;
                  final label = tabs[index].$2;
                  final isSelected = key == _controller.selectedOrderTab.value;
                  return GestureDetector(
                    onTap: () => _controller.selectedOrderTab.value = key,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(16),
                      ),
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
                        label,
                        style: TextStyle(
                          fontSize: Responsive.sp(13.5),
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : _navy,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Orders List + Bottom Delivery Illustration Footer
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadOrders,
              child: Obx(() {
                if (_controller.isLoadingOrders.value &&
                    _controller.orders.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: const [AppLoadingSkeleton(itemCount: 3)],
                  );
                }

                final filtered = _controller.filteredOrders;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    0,
                    horizontalPad,
                    Responsive.h(28),
                  ),
                  children: [
                    if (filtered.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: Responsive.h(28)),
                        child: AppEmptyState(
                          icon: Icons.delivery_dining_outlined,
                          title: _controller.ordersError.value.isNotEmpty
                              ? _controller.ordersError.value
                              : 'No ${_controller.selectedOrderTab.value.toLowerCase()} orders',
                          subtitle: 'Pull down to refresh delivery orders',
                        ),
                      )
                    else
                      ...filtered.map((order) {
                        final rawStatus =
                            (order['deliveryStatus'] ??
                                    order['status'] ??
                                    'Pending')
                                .toString();
                        final status = _controller.normalizeUiStatus(rawStatus);
                        final isPending =
                            status == 'Pending' || status == 'Preparing';
                        final isOut = status == 'Out for Delivery';
                        final badgeBg = isPending
                            ? const Color(0xFFFFE5E7)
                            : isOut
                                ? const Color(0xFFE6F7EA)
                                : const Color(0xFFE3F2FD);
                        final badgeFg = isPending
                            ? _primaryRed
                            : isOut
                                ? _green
                                : const Color(0xFF1565C0);

                        final orderId =
                            (order['billNumber'] ??
                                    order['orderId'] ??
                                    order['id'] ??
                                    '#ORD')
                                .toString();
                        final customer =
                            (order['customerName'] ??
                                    order['customer'] ??
                                    'Customer')
                                .toString();
                        final timeStr =
                            (order['createdAt'] ?? order['time'] ?? '')
                                .toString();
                        final rawAmount =
                            (order['totalAmount'] ?? order['amount'] ?? '0')
                                .toString();
                        final amountStr = rawAmount.startsWith('₹')
                            ? rawAmount
                            : '₹$rawAmount';

                        return InkWell(
                          onTap: () => _openOrderDetails(order),
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          child: Container(
                            margin: EdgeInsets.only(bottom: Responsive.h(14)),
                            padding: EdgeInsets.all(Responsive.w(16)),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(18),
                              ),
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        orderId.startsWith('#')
                                            ? orderId
                                            : '#$orderId',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(17),
                                          fontWeight: FontWeight.w900,
                                          color: _navy,
                                        ),
                                      ),
                                      SizedBox(height: Responsive.h(3)),
                                      Text(
                                        customer,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(15.5),
                                          fontWeight: FontWeight.w700,
                                          color: _navy,
                                        ),
                                      ),
                                      if (timeStr.isNotEmpty) ...[
                                        SizedBox(height: Responsive.h(4)),
                                        Text(
                                          timeStr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(13),
                                            color: const Color(0xFF5A6B7C),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(width: Responsive.w(8)),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      amountStr,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(18),
                                        fontWeight: FontWeight.w900,
                                        color: isPending ? _primaryRed : _navy,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(10)),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Responsive.w(12),
                                        vertical: Responsive.h(5),
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeBg,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(12.5),
                                          fontWeight: FontWeight.w800,
                                          color: badgeFg,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(width: Responsive.w(6)),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: _navy,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    SizedBox(height: Responsive.h(20)),
                    Column(
                      children: [
                        CircleAvatar(
                          radius: Responsive.r(36),
                          backgroundColor: const Color(0xFFFFEBEE),
                          child: Icon(
                            Icons.delivery_dining_rounded,
                            color: _primaryRed,
                            size: Responsive.sp(40),
                          ),
                        ),
                        SizedBox(height: Responsive.h(10)),
                        Text(
                          'Fast Delivery',
                          style: TextStyle(
                            fontSize: Responsive.sp(18),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                        Text(
                          'Happy Customers',
                          style: TextStyle(
                            fontSize: Responsive.sp(14),
                            color: const Color(0xFF5A6B7C),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
