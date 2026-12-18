// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/permission_service.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'bills_controller.dart';

class DigitalReceiptScreen extends StatefulWidget {
  final String? storeName;
  final String? amount;
  final String? billNo;
  final String? itemsCount;
  final String? dateTime;

  const DigitalReceiptScreen({
    super.key,
    this.storeName,
    this.amount,
    this.billNo,
    this.itemsCount,
    this.dateTime,
  });

  @override
  State<DigitalReceiptScreen> createState() => _DigitalReceiptScreenState();
}

class _DigitalReceiptScreenState extends State<DigitalReceiptScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late String _store;
  late String _amount;
  late String _billNo;
  late String _items;
  late String _dateTime;

  BillsController get _controller => Get.isRegistered<BillsController>()
      ? Get.find<BillsController>()
      : Get.put(BillsController());

  String _arg(String key, String fallback) {
    final args = Get.arguments;
    if (args is Map && args[key] != null) {
      return args[key].toString();
    }
    return fallback;
  }

  @override
  void initState() {
    super.initState();
    _store = widget.storeName ?? _arg('storeName', 'FreshMart Supermarket');
    _amount = widget.amount ?? _arg('amount', '₹752');
    _billNo = widget.billNo ?? _arg('billNo', '#FM20261212345');
    _items = widget.itemsCount ?? _arg('itemsCount', '3 Items');
    _dateTime =
        widget.dateTime ?? _arg('dateTime', '12 Dec 2026 • 02:15 PM');
    _syncReceipt();
  }

  Future<void> _syncReceipt() async {
    final live = await _controller.fetchReceipt(_billNo);
    if (live != null && mounted) {
      setState(() {
        _store = live['storeName'] ?? _store;
        _amount = live['amount'] ?? _amount;
        _billNo = live['billNo'] ?? _billNo;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStore = _store;
    final effectiveAmount = _amount;
    final effectiveBillNo = _billNo;
    final effectiveItems = _items;
    final effectiveDateTime = _dateTime;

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
              6,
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
                    'Digital Receipt',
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
                    SharePlus.instance.share(
                      ShareParams(
                        text:
                            'Discount India Receipt\nStore: $_store\nBill: $_billNo\nAmount: $_amount',
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.share_outlined,
                    color: _navy,
                    size: Responsive.w(23),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(22),
                8,
                Responsive.w(22),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Green Success Check Circle
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _green.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 34,
                          backgroundColor: _green,
                          child: Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(14)),

                      Text(
                        'Payment Successful!',
                        style: TextStyle(
                          fontSize: Responsive.sp(21),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        effectiveAmount,
                        style: TextStyle(
                          fontSize: Responsive.sp(38),
                          fontWeight: FontWeight.w900,
                          color: _navy,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        effectiveDateTime,
                        style: TextStyle(
                          fontSize: Responsive.sp(14),
                          color: const Color(0xFF5A6B7C),
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 3. White Receipt Card with Dashed Divider & Barcode
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(20)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(22)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.08),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _receiptField('Store Name', effectiveStore),
                            SizedBox(height: Responsive.h(14)),
                            _receiptField('Bill No.', effectiveBillNo),
                            SizedBox(height: Responsive.h(14)),
                            _receiptField('Items', effectiveItems),
                            SizedBox(height: Responsive.h(16)),

                            // Dashed Divider
                            CustomPaint(
                              size: const Size(double.infinity, 1),
                              painter: _DashedLinePainter(),
                            ),
                            SizedBox(height: Responsive.h(16)),

                            // Total Amount Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Amount',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(17.5),
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
                                  ),
                                ),
                                Text(
                                  effectiveAmount,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(20),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: Responsive.h(20)),

                            // Receipt Barcode
                            SizedBox(
                              height: 54,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _ReceiptBarcodePainter(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(20)),

                      // 4. Download Receipt Red CTA
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(52),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (Get.isRegistered<PermissionService>()) {
                              await Get.find<PermissionService>()
                                  .requestPhotosPermission();
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Receipt PDF downloaded!'),
                                backgroundColor: _green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          icon: const Icon(Icons.download_rounded),
                          label: Text(
                            'Download Receipt',
                            style: TextStyle(
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 5. Share Receipt Outlined Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(52),
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              Get.toNamed(AppRoutes.deliveryTracking),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _primaryRed,
                            side:
                                const BorderSide(color: _primaryRed, width: 1.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          icon: const Icon(
                            Icons.local_shipping_outlined,
                            size: 20,
                          ),
                          label: Text(
                            'Track Order Delivery',
                            style: TextStyle(
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.sp(13.5),
            color: const Color(0xFF6B7B8C),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: Responsive.sp(16.5),
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0D7DE)
      ..strokeWidth = 1.4;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 6, 0), paint);
      x += 11;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReceiptBarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final pattern = [
      3, 2, 5, 2, 4, 2, 6, 3, 2, 4, 2, 5, 3, 2, 6, 2, 4, 3, 5, 2, 4, 2, 6, 3, 4,
    ];
    double x = 8;
    for (int i = 0; i < pattern.length && x < size.width - 8; i++) {
      final w = pattern[i].toDouble();
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + (i.isEven ? 4.5 : 3.5);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
