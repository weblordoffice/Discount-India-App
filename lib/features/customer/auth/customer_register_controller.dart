import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../data/customer_mock_data.dart';

class CustomerRegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: 'Rahul Sharma');
  final emailController = TextEditingController(text: 'rahul@example.com');
  final mobileController = TextEditingController(text: '+91 98765 43210');

  final RxString selectedLocation = CustomerMockData.locations.first.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    super.onClose();
  }

  void createAccount() {
    if (!(formKey.currentState?.validate() ?? false)) return;

    CustomSnackbar.success(
      'Profile created! Let\'s verify your mobile number.',
      title: 'Account Ready',
    );
    Get.toNamed(
      AppRoutes.customerOtp,
      arguments: {
        'isMobile': true,
        'target': mobileController.text.trim(),
        'goToHome': true,
      },
    );
  }
}
