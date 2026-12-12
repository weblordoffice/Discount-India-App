import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../customer/widgets/customer_widgets.dart';
import '../auth/merchant_login_view.dart';

/// Screen 10 (Merchant): My Store QR (Green & Gradient Green Theme).
class MerchantStoreQrView extends StatelessWidget {
  const MerchantStoreQrView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'My Store QR',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.merchantCardStart,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: AppColors.merchantGreen,
                      size: 38,
                    ),
                  ),
                ),
                SizedBox(height: r.h(12)),
                Text(
                  'FreshMart Supermarket',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(19),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Store ID: #MS1234',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(13),
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: r.h(22)),

                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.merchantBorder,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.merchantGreen.withValues(alpha: 0.10),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: r.w(200),
                      height: r.w(200),
                      child: const CustomPaint(painter: StoreQrCodePainter()),
                    ),
                  ),
                ),
                SizedBox(height: r.h(22)),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.merchantCardStart,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.merchantGreen,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Ask customers to scan this QR at store',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.merchantGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(20)),

                CustomButton(
                  label: 'Download QR',
                  gradient: merchantGreenGradient,
                  leadingIcon: const Icon(
                    Icons.download_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => CustomSnackbar.success(
                    'Store QR saved to gallery!',
                    title: 'QR Downloaded',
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
