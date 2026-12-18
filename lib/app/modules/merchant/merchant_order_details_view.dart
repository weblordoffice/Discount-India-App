// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'merchant_orders_controller.dart';

/// Merchant order detail and delivery status update screen.
class MerchantOrderDetailsScreen extends StatefulWidget {
  final Map<String, String>? order;

  const MerchantOrderDetailsScreen({super.key, this.order});

  @override
  State<MerchantOrderDetailsScreen> createState() =>
      _MerchantOrderDetailsScreenState();
}

class _MerchantOrderDetailsScreenState
    extends State<MerchantOrderDetailsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantOrdersController _controller;
  late final Map<String, String> _order;
  late String _selectedStatus;

  final List<String> _statuses = const [
    'Order Placed',
    'Preparing',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantOrdersController>()
        ? Get.find<MerchantOrdersController>()
        : Get.put(MerchantOrdersController());

    final args = Get.arguments;
    if (args is Map<String, String>) {
      _order = args;
    } else if (args is Map) {
      _order = args.map((k, v) => MapEntry(k.toString(), v.toString()));
    } else {
      _order = widget.order ?? const {};
    }

    final rawStatus =
        (_order['deliveryStatus'] ?? _order['status'] ?? 'Order Placed')
            .toString();
    final normalized = _controller.normalizeUiStatus(rawStatus);
    _selectedStatus = _statuses.contains(normalized)
        ? normalized
        : 'Order Placed';
  }

  Future<void> _onUpdateStatus() async {
    final billId =
        (_order['id'] ??
                _order['_id'] ??
                _order['billNumber'] ??
                _order['orderId'] ??
                '')
            .toString();
    final ok = await _controller.updateDeliveryStatus(
      billId: billId,
      uiStatus: _selectedStatus,
    );
    if (!mounted) return;
    if (ok) {
      Get.back<String>(result: _selectedStatus);
    }
  }

  int get _currentStepIndex => _statuses.indexOf(_selectedStatus);

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    const stepLabels = [
      'Order\nPlaced',
      'Preparing',
      'Out for\nDelivery',
      'Delivered',
    ];

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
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
                    'Order Details',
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

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(28),
              ),
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Order Summary + 4-Step Progress Card
                    Container(
                      padding: EdgeInsets.all(Responsive.w(18)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  _order['id'] ?? '#D1002',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(22),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                              ),
                              SizedBox(width: Responsive.w(8)),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(12),
                                  vertical: Responsive.h(5),
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F7EA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  _selectedStatus,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12.5),
                                    fontWeight: FontWeight.w800,
                                    color: _green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Responsive.h(10)),
                          Text(
                            'Customer: ${_order['customer'] ?? 'Customer'}',
                            style: TextStyle(
                              fontSize: Responsive.sp(15.5),
                              fontWeight: FontWeight.w700,
                              color: _navy,
                            ),
                          ),
                          if ((_order['phone'] ?? '').toString().isNotEmpty) ...[
                            SizedBox(height: Responsive.h(4)),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_rounded,
                                  color: _navy,
                                  size: Responsive.sp(17),
                                ),
                                SizedBox(width: Responsive.w(6)),
                                Expanded(
                                  child: Text(
                                    _order['phone'].toString(),
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      fontWeight: FontWeight.w700,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          SizedBox(height: Responsive.h(20)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(stepLabels.length, (i) {
                              final isReached = i <= _currentStepIndex;
                              return Expanded(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 3,
                                            color: i == 0
                                                ? Colors.transparent
                                                : isReached
                                                ? _green
                                                : const Color(0xFFD5DEE7),
                                          ),
                                        ),
                                        CircleAvatar(
                                          radius: Responsive.r(15),
                                          backgroundColor: isReached
                                              ? _green
                                              : const Color(0xFFD5DEE7),
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: Responsive.sp(17),
                                            color: isReached
                                                ? Colors.white
                                                : const Color(0xFF9AA8B6),
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            height: 3,
                                            color: i == stepLabels.length - 1
                                                ? Colors.transparent
                                                : i < _currentStepIndex
                                                ? _green
                                                : const Color(0xFFD5DEE7),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: Responsive.h(8)),
                                    Text(
                                      stepLabels[i],
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(11.5),
                                        fontWeight: isReached
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isReached
                                            ? _navy
                                            : const Color(0xFF8C9AA8),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(20)),

                    // 3. Delivery Address Section
                    Text(
                      'Delivery Address',
                      style: TextStyle(
                        fontSize: Responsive.sp(17.5),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(10)),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(Responsive.w(16)),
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
                          CircleAvatar(
                            radius: Responsive.r(22),
                            backgroundColor: const Color(0xFFFFEBEE),
                            child: Icon(
                              Icons.location_on_rounded,
                              color: _primaryRed,
                              size: Responsive.sp(24),
                            ),
                          ),
                          SizedBox(width: Responsive.w(14)),
                          Expanded(
                            child: Text(
                              _order['address'] ??
                                  '45 Green Park, Bengaluru - 560076',
                              style: TextStyle(
                                fontSize: Responsive.sp(15),
                                fontWeight: FontWeight.w700,
                                color: _navy,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(20)),

                    // 4. Update Status Dropdown
                    Text(
                      'Update Status',
                      style: TextStyle(
                        fontSize: Responsive.sp(17.5),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(10)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(14),
                        vertical: Responsive.h(4),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(16)),
                        border: Border.all(color: const Color(0xFFD5DEE7)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.arrow_drop_down_rounded,
                            color: _navy,
                            size: 28,
                          ),
                          items: _statuses.map((s) {
                            return DropdownMenuItem(
                              value: s,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delivery_dining_rounded,
                                    color: _primaryRed,
                                    size: Responsive.sp(24),
                                  ),
                                  SizedBox(width: Responsive.w(12)),
                                  Flexible(
                                    child: Text(
                                      s,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16),
                                        fontWeight: FontWeight.w700,
                                        color: _navy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedStatus = val);
                            }
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: Responsive.h(28)),

                    // 5. Update Status CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(54),
                      child: Obx(
                        () => ElevatedButton(
                          onPressed: _controller.isUpdatingStatus.value
                              ? null
                              : _onUpdateStatus,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                Responsive.r(14),
                              ),
                            ),
                          ),
                          child: _controller.isUpdatingStatus.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Update Status',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(17),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
