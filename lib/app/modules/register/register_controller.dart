import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../data/services/auth_api_service.dart';
import '../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final phoneNumber = ''.obs;
  final role = 'customer'.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      phoneNumber.value = (args['phoneNumber'] ?? '').toString();
      final argRole = args['role']?.toString();
      if (argRole != null && argRole.isNotEmpty) {
        role.value = argRole;
      }
    }
    if (role.value == 'customer' && Get.isRegistered<GetStorage>()) {
      final savedRole = Get.find<GetStorage>().read<String>(
        StorageKeys.userRole,
      );
      if (savedRole != null && savedRole.isNotEmpty) {
        role.value = savedRole;
      }
    }
  }

  Future<void> completeRegistration({
    required String fullName,
    required String email,
    required String cityOrPincode,
    String? referralCode,
    required String phone,
    required String userRole,
  }) async {
    isSubmitting.value = true;
    try {
      if (Get.isRegistered<GetStorage>()) {
        final storage = Get.find<GetStorage>();
        await storage.write(StorageKeys.userRole, userRole);
        await storage.write(StorageKeys.userProfile, {
          'name': fullName,
          'email': email,
          'city': cityOrPincode,
          'phone': phone,
          'role': userRole,
          if (referralCode != null && referralCode.isNotEmpty)
            'referralCode': referralCode,
        });
      }

      if (Get.isRegistered<AuthApiService>()) {
        final authService = Get.find<AuthApiService>();
        if (!authService.isLoggedIn) {
          try {
            await authService.register(
              name: fullName,
              phone: phone,
              email: email,
              password: phone.length >= 6 ? phone : 'Discount@123',
              role: userRole,
            );
          } catch (e) {
            debugPrint('Register API skipped: $e');
          }
        }
      }

      Get.offAllNamed(
        userRole == 'merchant' ? AppRoutes.storeRegistration : AppRoutes.home,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
