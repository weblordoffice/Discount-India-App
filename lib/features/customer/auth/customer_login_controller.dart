import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/custom_snackbar.dart';

class CustomerLoginController extends GetxController {
  final RxBool isMobileTab = false.obs;
  final RxBool isLoading = false.obs;

  final formKey = GlobalKey<FormState>();
  final emailOrMobileController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onClose() {
    emailOrMobileController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void switchTab(bool mobile) {
    if (isMobileTab.value == mobile) return;
    isMobileTab.value = mobile;
    emailOrMobileController.clear();
  }

  void submitLogin() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final target = emailOrMobileController.text.trim();
    Get.toNamed(
      AppRoutes.customerOtp,
      arguments: {
        'isMobile': isMobileTab.value,
        'target': target.isEmpty
            ? (isMobileTab.value ? '+91 98765 43210' : 'john@example.com')
            : target,
      },
    );
  }

  void continueWithGoogle() {
    CustomSnackbar.success(
      'Signed in with Google successfully!',
      title: 'Welcome',
    );
    Get.offAllNamed(AppRoutes.customerMain);
  }
}
