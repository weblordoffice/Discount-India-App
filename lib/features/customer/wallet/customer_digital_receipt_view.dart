import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../main/customer_main_controller.dart';

/// Screen 22: Digital Receipt (Blue Theme).
class CustomerDigitalReceiptView extends StatelessWidget {
  const CustomerDigitalReceiptView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final bill =
        (Get.arguments as BillHistoryItem?) ??
        const BillHistoryItem(
          storeName: 'FreshMart Supermarket',
          amount: 752,
          date: '12 Dec 2026',
          status: 'Paid',
          billNo: '#FM20261212345',
          itemsCount: 3,
        );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Digital Receipt',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => CustomSnackbar.info('Receipt ready to share.'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 80),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                SizedBox(height: r.h(14)),
                Text(
                  'Payment Successful!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(20),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(6)),
                Text(
                  '₹${bill.amount}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(32),
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: r.h(4)),
                Text(
                  '${bill.date} • 02:15 PM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(13),
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: r.h(20)),

                // Receipt Details Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReceiptRow(
                        label: 'Store Name',
                        value: bill.storeName,
                      ),
                      const SizedBox(height: 12),
                      _ReceiptRow(label: 'Bill No.', value: bill.billNo),
                      const SizedBox(height: 12),
                      _ReceiptRow(
                        label: 'Items',
                        value: '${bill.itemsCount} Items',
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: AppColors.divider),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: r.sp(15),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '₹${bill.amount}',
                            style: TextStyle(
                              fontSize: r.sp(18),
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const SizedBox(
                        height: 44,
                        width: double.infinity,
                        child: CustomPaint(painter: _ReceiptBarcodePainter()),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(20)),

                CustomButton(
                  label: 'Download Receipt',
                  leadingIcon: const Icon(
                    Icons.download_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => CustomSnackbar.success(
                    'Receipt ${bill.billNo} downloaded.',
                    title: 'Downloaded',
                  ),
                ),
                SizedBox(height: r.h(12)),
                CustomButton(
                  label: 'Share Receipt',
                  variant: CustomButtonVariant.outlined,
                  borderColor: AppColors.primary,
                  foregroundColor: AppColors.primary,
                  leadingIcon: const Icon(
                    Icons.share_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  onPressed: () => CustomSnackbar.info(
                    'Sharing receipt ${bill.billNo}...',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _ReceiptBarcodePainter extends CustomPainter {
  const _ReceiptBarcodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F172A);
    const widths = [2, 1, 3, 1, 2, 4, 1, 2, 1, 3, 2, 1, 3, 2, 1, 2, 4, 1, 2];
    final total = widths.fold<int>(0, (a, b) => a + b + 1);
    final unit = size.width / total;
    var x = 0.0;
    for (final w in widths) {
      canvas.drawRect(Rect.fromLTWH(x, 0, w * unit, size.height), paint);
      x += (w + 1) * unit;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
