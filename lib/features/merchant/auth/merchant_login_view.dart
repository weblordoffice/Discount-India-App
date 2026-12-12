import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';

const LinearGradient merchantGreenGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF22C55E), AppColors.merchantGreen],
);

/// Screen 1 (Merchant): Merchant Login (Green & Gradient Green Theme).
class MerchantLoginView extends StatefulWidget {
  const MerchantLoginView({super.key});

  @override
  State<MerchantLoginView> createState() => _MerchantLoginViewState();
}

class _MerchantLoginViewState extends State<MerchantLoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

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
                  Center(
                    child: Container(
                      width: r.w(68),
                      height: r.w(68),
                      decoration: BoxDecoration(
                        gradient: merchantGreenGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.merchantGreen.withValues(
                              alpha: 0.28,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(12)),
                  Text(
                    'Discount App',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(22),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: merchantGreenGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Merchant',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(18)),
                  Text(
                    'Welcome Back!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(25),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.h(4)),
                  Text(
                    'Login to your merchant account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: r.sp(14),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: r.h(24)),

                  CustomTextField(
                    controller: _emailController,
                    hintText: 'Email or Mobile Number',
                    prefixIcon: const Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  SizedBox(height: r.h(14)),

                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  SizedBox(height: r.h(22)),

                  CustomButton(
                    label: 'Login',
                    gradient: merchantGreenGradient,
                    onPressed: () => Get.toNamed(AppRoutes.merchantOtp),
                  ),
                  SizedBox(height: r.h(14)),

                  Center(
                    child: GestureDetector(
                      onTap: () => CustomSnackbar.info(
                        'Password reset link sent to your registered email.',
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: r.sp(13.5),
                          fontWeight: FontWeight.w600,
                          color: AppColors.merchantGreen,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: r.h(18)),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.divider)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: AppColors.divider)),
                    ],
                  ),
                  SizedBox(height: r.h(18)),

                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          fontSize: r.sp(13.5),
                          color: AppColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.merchantRegister),
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: r.sp(13.5),
                            fontWeight: FontWeight.w700,
                            color: AppColors.merchantGreen,
                          ),
                        ),
                      ),
                    ],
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
