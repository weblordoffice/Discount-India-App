import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../customer/widgets/customer_widgets.dart';
import 'merchant_login_view.dart';

/// Screen 2 (Merchant): OTP Verification (Green & Gradient Green Theme).
class MerchantOtpView extends StatefulWidget {
  const MerchantOtpView({super.key});

  @override
  State<MerchantOtpView> createState() => _MerchantOtpViewState();
}

class _MerchantOtpViewState extends State<MerchantOtpView> {
  String _otp = '';
  int _seconds = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
        if (mounted) setState(() => _seconds = 0);
      } else {
        if (mounted) setState(() => _seconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final formatted = '00:${_seconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.surface,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: Get.back,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.h(14)),
                  Center(
                    child: Container(
                      width: r.w(82),
                      height: r.w(82),
                      decoration: BoxDecoration(
                        color: AppColors.merchantCardStart,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        color: AppColors.merchantGreen,
                        size: 42,
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(22)),
                  Text(
                    'OTP Verification',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(24),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.h(8)),
                  Text(
                    'Enter the 6-digit code sent to\n+91 98765 43210',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(14),
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: r.h(28)),

                  OtpCodeBoxes(onChanged: (v) => _otp = v),
                  SizedBox(height: r.h(22)),

                  Center(
                    child: Text(
                      'Resend OTP in $formatted',
                      style: TextStyle(
                        fontSize: r.sp(13.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.merchantGreen,
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(24)),

                  CustomButton(
                    label: 'Verify',
                    gradient: merchantGreenGradient,
                    onPressed: () {
                      if (_otp.isNotEmpty && _otp.length < 6) {
                        CustomSnackbar.warning(
                          'Please enter all 6 digits.',
                          title: 'Incomplete OTP',
                        );
                        return;
                      }
                      Get.offAllNamed(AppRoutes.merchantDashboard);
                    },
                  ),
                  SizedBox(height: r.h(20)),

                  Center(
                    child: GestureDetector(
                      onTap: _seconds == 0 ? _startTimer : null,
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: r.sp(13.5),
                            color: AppColors.textSecondary,
                          ),
                          children: const [
                            TextSpan(text: "Didn't receive code? "),
                            TextSpan(
                              text: 'Resend',
                              style: TextStyle(
                                color: AppColors.merchantGreen,
                                fontWeight: FontWeight.w700,
                              ),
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
        ),
      ),
    );
  }
}
