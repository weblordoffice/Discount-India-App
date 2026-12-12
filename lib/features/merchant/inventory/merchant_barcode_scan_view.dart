import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../auth/merchant_login_view.dart';
import '../data/merchant_mock_data.dart';
import '../merchant_controller.dart';

/// Screen 13: Barcode Scan + Price Update (Dark Navy + Blue Gradient Theme).
class MerchantBarcodeScanView extends StatefulWidget {
  const MerchantBarcodeScanView({super.key});

  @override
  State<MerchantBarcodeScanView> createState() =>
      _MerchantBarcodeScanViewState();
}

class _MerchantBarcodeScanViewState extends State<MerchantBarcodeScanView> {
  late final MerchantProduct _product;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _product =
        (Get.arguments as MerchantProduct?) ?? MerchantMockData.products.first;
    _priceController = TextEditingController(
      text: (_product.price + 2).toString(),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<MerchantController>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF062C1E),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Scan Barcode',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: r.sp(18),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Glowing Blue Scanner Frame + Vector Barcode
                      Container(
                        width: r.w(240),
                        height: r.h(140),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF4ADE80),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF4ADE80,
                              ).withValues(alpha: 0.35),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: const CustomPaint(painter: _BarcodePainter()),
                      ),
                      SizedBox(height: r.h(16)),
                      Text(
                        'Align barcode within frame',
                        style: TextStyle(
                          fontSize: r.sp(14),
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom White Price Update Sheet
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(r.horizontalPadding),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF5FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _product.icon,
                                color: _product.accentColor,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _product.name,
                                    style: TextStyle(
                                      fontSize: r.sp(16),
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Current Price: ₹${_product.price}',
                                    style: TextStyle(
                                      fontSize: r.sp(13.5),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: r.h(16)),
                        CustomTextField(
                          controller: _priceController,
                          label: 'Update Price',
                          keyboardType: TextInputType.number,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 16, right: 6),
                            child: Text(
                              '₹',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: r.h(18)),
                        CustomButton(
                          label: 'Update Price',
                          gradient: merchantGreenGradient,
                          onPressed: () {
                            final parsed =
                                int.tryParse(_priceController.text.trim()) ??
                                _product.price;
                            controller.updateProductPrice(_product.id, parsed);
                            Get.back();
                          },
                        ),
                      ],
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

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F172A);
    const widths = [3, 1, 2, 4, 1, 2, 1, 3, 2, 1, 4, 2, 1, 3, 1, 2, 3, 1, 4];
    final totalUnits = widths.fold<int>(0, (a, b) => a + b + 1);
    final unitW = size.width / totalUnits;
    var x = 0.0;

    for (final w in widths) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, w * unitW, size.height),
        paint,
      );
      x += (w + 1) * unitW;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
