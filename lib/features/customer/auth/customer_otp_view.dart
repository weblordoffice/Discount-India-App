import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../widgets/customer_widgets.dart';
import 'customer_otp_controller.dart';

/// Screens 3 & 4: Email OTP Verify & Mobile OTP Verify.
class CustomerOtpView extends GetView<CustomerOtpController> {
  const CustomerOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final isMobile = controller.isMobile;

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
                  SizedBox(height: r.h(12)),
                  Center(child: _OtpHeaderBadge(isMobile: isMobile, size: r.w(82))),
                  SizedBox(height: r.h(24)),
                  Text(
                    isMobile ? 'Verify Your Mobile' : 'Verify Your Email',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(25),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: r.h(10)),
                  Text(
                    'Enter the 6-digit code sent to\n${controller.target}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(14.5),
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: r.h(30)),

                  OtpCodeBoxes(
                    onChanged: (code) => controller.otpCode.value = code,
                  ),
                  SizedBox(height: r.h(24)),

                  Obx(() {
                    final canResend = controller.secondsRemaining.value == 0;
                    return Center(
                      child: GestureDetector(
                        onTap: canResend ? controller.resendOtp : null,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: r.sp(13.5),
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: canResend
                                    ? 'Didn\'t receive code? '
                                    : 'Resend OTP in ',
                              ),
                              TextSpan(
                                text: canResend
                                    ? 'Resend OTP'
                                    : controller.formattedTimer,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: r.h(28)),

                  CustomButton(
                    label: 'Verify',
                    onPressed: controller.verify,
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

class _OtpHeaderBadge extends StatelessWidget {
  const _OtpHeaderBadge({required this.isMobile, required this.size});

  final bool isMobile;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5FF),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              isMobile ? Icons.smartphone_rounded : Icons.mail_outline_rounded,
              color: AppColors.primary,
              size: size * 0.52,
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
