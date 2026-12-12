import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../customer/widgets/customer_widgets.dart';

/// Screen 7 (Merchant): Customer QR Scanner (Dark Emerald + Glowing Green Frame).
class MerchantCustomerQrScannerView extends StatelessWidget {
  const MerchantCustomerQrScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF062C1E),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                        'Scan Customer QR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: r.sp(18),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      CustomSnackbar.success(
                        'Customer Rahul Sharma scanned for 5% cashback!',
                        title: 'QR Scanned',
                      );
                      Get.back();
                    },
                    child: Container(
                      width: r.w(230),
                      height: r.w(230),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFF4ADE80),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF4ADE80,
                            ).withValues(alpha: 0.32),
                            blurRadius: 26,
                          ),
                        ],
                      ),
                      child: const CustomPaint(painter: StoreQrCodePainter()),
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flashlight_on_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              SizedBox(height: r.h(18)),
              Text(
                'Scan Customer QR\nfor Billing & Cashback',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: r.sp(14.5),
                  color: Colors.white.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              SizedBox(height: r.h(34)),
            ],
          ),
        ),
      ),
    );
  }
}
