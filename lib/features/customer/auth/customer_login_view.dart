import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../widgets/customer_widgets.dart';
import 'customer_login_controller.dart';

/// Screen 2: Customer Login with Email / Mobile segmented tabs and Google SSO.
class CustomerLoginView extends GetView<CustomerLoginController> {
  const CustomerLoginView({super.key});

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
              child: Form(
                key: controller.formKey,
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
                    const Center(child: BrandBagLogo(size: 62)),
                    SizedBox(height: r.h(16)),
                    Text(
                      'Welcome Back!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(26),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: r.h(6)),
                    Text(
                      'Sign in to continue saving',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(14.5),
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: r.h(24)),

                    // Email / Mobile Underline Tabs
                    Obx(() {
                      final isMobile = controller.isMobileTab.value;
                      return Row(
                        children: [
                          Expanded(
                            child: _AuthTabItem(
                              label: 'Email',
                              active: !isMobile,
                              onTap: () => controller.switchTab(false),
                            ),
                          ),
                          Expanded(
                            child: _AuthTabItem(
                              label: 'Mobile',
                              active: isMobile,
                              onTap: () => controller.switchTab(true),
                            ),
                          ),
                        ],
                      );
                    }),
                    SizedBox(height: r.h(22)),

                    Obx(() {
                      final isMobile = controller.isMobileTab.value;
                      return CustomTextField(
                        controller: controller.emailOrMobileController,
                        hintText: isMobile
                            ? 'Enter mobile number (+91)'
                            : 'Enter your email address',
                        keyboardType: isMobile
                            ? TextInputType.phone
                            : TextInputType.emailAddress,
                        prefixIcon: Icon(
                          isMobile
                              ? Icons.phone_android_rounded
                              : Icons.mail_outline_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        validator: (val) {
                          final v = val?.trim() ?? '';
                          if (v.isEmpty) {
                            return isMobile
                                ? 'Please enter your mobile number'
                                : 'Please enter your email address';
                          }
                          return null;
                        },
                      );
                    }),
                    SizedBox(height: r.h(14)),

                    CustomTextField(
                      controller: controller.passwordController,
                      hintText: 'Enter password',
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      validator: (val) {
                        if ((val ?? '').length < 4) {
                          return 'Password must be at least 4 characters';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: r.h(22)),

                    CustomButton(
                      label: 'Login',
                      onPressed: controller.submitLogin,
                    ),
                    SizedBox(height: r.h(18)),

                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.divider)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or',
                            style: TextStyle(
                              fontSize: r.sp(13),
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.divider)),
                      ],
                    ),
                    SizedBox(height: r.h(18)),

                    CustomButton(
                      label: 'Continue with Google',
                      variant: CustomButtonVariant.outlined,
                      leadingIcon: const _GoogleBadge(),
                      onPressed: controller.continueWithGoogle,
                    ),
                    SizedBox(height: r.h(24)),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            fontSize: r.sp(13.5),
                            color: AppColors.textSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.customerRegister),
                          child: Text(
                            'Register',
                            style: TextStyle(
                              fontSize: r.sp(13.5),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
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
      ),
    );
  }
}

class _AuthTabItem extends StatelessWidget {
  const _AuthTabItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2.5,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.divider,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleBadge extends StatelessWidget {
  const _GoogleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFFEA4335),
          ),
        ),
      ),
    );
  }
}
