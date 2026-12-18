// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';

/// Merchant bill confirmation screen showing cashback and commission breakdown.
class BillSuccessScreen extends StatelessWidget {
  final int billAmount;

  const BillSuccessScreen({super.key, this.billAmount = 56});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  Map<String, dynamic> _resolvedBill() {
    final args = Get.arguments;
    if (args is Map) {
      return Map<String, dynamic>.from(args);
    }
    return {'totalAmount': args is int ? args : billAmount};
  }

  @override
  Widget build(BuildContext context) {
    final bill = _resolvedBill();
    final amountNum =
        (bill['totalAmount'] as num?)?.toDouble() ??
        double.tryParse((bill['billAmount'] ?? billAmount).toString()) ??
        billAmount.toDouble();
    final amountDisplay = amountNum % 1 == 0
        ? amountNum.toInt().toString()
        : amountNum.toStringAsFixed(2);
    final cashbackNum =
        (bill['cashbackAmount'] as num?)?.toDouble() ?? (amountNum * 0.05);
    final commissionNum =
        (bill['commissionAmount'] as num?)?.toDouble() ?? (amountNum * 0.005);
    final cashback = cashbackNum.toStringAsFixed(2);
    final commission = commissionNum.toStringAsFixed(2);
    final billNumber =
        (bill['billNumber'] ?? bill['billNo'] ?? '#BIL').toString();
    final paymentMethod =
        (bill['paymentMethod'] ?? 'Cash/Wallet').toString();
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPad,
          Responsive.h(18),
          horizontalPad,
          Responsive.h(30),
        ),
        child: ResponsiveContainer(
          child: Column(
            children: [
              Text(
                'Bill Receipt',
                style: TextStyle(
                  fontSize: Responsive.sp(20),
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              SizedBox(height: Responsive.h(24)),
              Container(
                padding: EdgeInsets.all(Responsive.w(10)),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: Responsive.r(38),
                  backgroundColor: _green,
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: Responsive.sp(44),
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(16)),
              Text(
                'Bill Generated Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Responsive.sp(22),
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              SizedBox(height: Responsive.h(4)),
              Text(
                'Txn ID: $billNumber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Responsive.sp(13),
                  color: const Color(0xFF5A6B7C),
                ),
              ),
              SizedBox(height: Responsive.h(22)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: Responsive.h(20),
                  horizontal: Responsive.w(18),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F0),
                  borderRadius: BorderRadius.circular(Responsive.r(18)),
                  border: Border.all(color: const Color(0xFFB7E4C7)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Bill Amount',
                      style: TextStyle(
                        fontSize: Responsive.sp(15),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F5E38),
                      ),
                    ),
                    SizedBox(height: Responsive.h(4)),
                    Text(
                      '₹$amountDisplay',
                      style: TextStyle(
                        fontSize: Responsive.sp(36),
                        fontWeight: FontWeight.w900,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(6)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(12),
                        vertical: Responsive.h(4),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4EFE0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Paid via $paymentMethod',
                        style: TextStyle(
                          fontSize: Responsive.sp(12.5),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1B5E36),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(14)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Responsive.w(16)),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7EA),
                  borderRadius: BorderRadius.circular(Responsive.r(16)),
                  border: Border.all(color: const Color(0xFFB7E4BF)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.card_giftcard_rounded,
                      color: _green,
                      size: Responsive.sp(34),
                    ),
                    SizedBox(width: Responsive.w(16)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cashback Earned',
                            style: TextStyle(
                              fontSize: Responsive.sp(14),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1F5E38),
                            ),
                          ),
                          Text(
                            '₹$cashback (5%)',
                            style: TextStyle(
                              fontSize: Responsive.sp(18.5),
                              fontWeight: FontWeight.w900,
                              color: _navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(14)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Responsive.w(16)),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF6DC),
                  borderRadius: BorderRadius.circular(Responsive.r(16)),
                  border: Border.all(color: const Color(0xFFF3D99B)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      color: const Color(0xFFF9A825),
                      size: Responsive.sp(34),
                    ),
                    SizedBox(width: Responsive.w(16)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Merchant Commission',
                            style: TextStyle(
                              fontSize: Responsive.sp(14),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF6D4C00),
                            ),
                          ),
                          Text(
                            '₹$commission (0.5%)',
                            style: TextStyle(
                              fontSize: Responsive.sp(18.5),
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF4E3400),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Responsive.h(24)),
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.merchantBills),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded),
                  label: Text(
                    'View Receipt',
                    style: TextStyle(
                      fontSize: Responsive.sp(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(12)),
              SizedBox(
                width: double.infinity,
                height: Responsive.h(52),
                child: OutlinedButton.icon(
                  onPressed: () => Get.back<void>(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _primaryRed,
                    side: const BorderSide(color: _primaryRed, width: 1.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: Text(
                    'New Bill',
                    style: TextStyle(
                      fontSize: Responsive.sp(16),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
