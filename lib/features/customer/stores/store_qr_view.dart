import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../data/customer_mock_data.dart';
import '../widgets/customer_widgets.dart';

/// Screen 9: Store QR / Check-in dark-navy confirmation screen.
class StoreQrView extends StatelessWidget {
  const StoreQrView({super.key});

  @override
  Widget build(BuildContext context) {
    final store =
        (Get.arguments as StoreModel?) ?? CustomerMockData.stores.first;
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1D4E),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: r.horizontalPadding,
                vertical: r.h(16),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                child: Column(
                  children: [
                    Row(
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
                            store.name,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: r.sp(17),
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    SizedBox(height: r.h(26)),

                    // Crisp White QR Card
                    Container(
                      padding: EdgeInsets.all(r.w(22)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.30),
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: r.w(210),
                        height: r.w(210),
                        child: const CustomPaint(
                          painter: StoreQrCodePainter(),
                        ),
                      ),
                    ),
                    SizedBox(height: r.h(30)),

                    // Scan Successful Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Scan Successful!',
                          style: TextStyle(
                            fontSize: r.sp(20),
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.h(12)),
                    Text(
                      'Check-in Complete',
                      style: TextStyle(
                        fontSize: r.sp(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: r.h(6)),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: r.sp(14.5),
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                        children: const [
                          TextSpan(text: 'Earn '),
                          TextSpan(
                            text: '5% Cashback',
                            style: TextStyle(
                              color: Color(0xFF4ADE80),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.h(36)),

                    CustomButton(
                      label: 'Back to Home',
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), AppColors.primary],
                      ),
                      onPressed: () => Get.offAllNamed(AppRoutes.customerMain),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
