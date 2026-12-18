import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/network/api_exception.dart';
import '../../data/services/auth_api_service.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthApiService _authService = Get.find<AuthApiService>();

  final isSendingOtp = false.obs;
  final selectedRole = 'customer'.obs;
  final authMode = 'phone'.obs; // 'phone' | 'email'

  String get selectedRoleLabel =>
      selectedRole.value == 'merchant' ? 'Merchant' : 'Customer';

  void setAuthMode(String mode) {
    if (mode == 'phone' || mode == 'email') {
      authMode.value = mode;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final argRole =
        Get.arguments is Map ? Get.arguments['role']?.toString() : null;
    if (argRole != null && argRole.isNotEmpty) {
      selectedRole.value = argRole;
    } else if (Get.isRegistered<GetStorage>()) {
      final storedRole =
          Get.find<GetStorage>().read<String>(StorageKeys.userRole);
      if (storedRole != null && storedRole.isNotEmpty) {
        selectedRole.value = storedRole;
      }
    }
  }

  void setRoleIfProvided(String? role) {
    if (role != null && role.isNotEmpty) {
      selectedRole.value = role;
    }
  }

  /// Calls `POST /api/v1/auth/send-otp` or `POST /api/v1/auth/email-otp/send`.
  Future<String?> sendOtp(String identifier) async {
    isSendingOtp.value = true;
    try {
      if (authMode.value == 'email') {
        await _authService.sendEmailOtp(email: identifier);
      } else {
        await _authService.sendSmsOtp(phone: identifier);
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    } finally {
      isSendingOtp.value = false;
    }
  }

  /// Calls `POST /api/v1/auth/verify-otp` or `POST /api/v1/auth/email-otp/verify`.
  Future<({String? error, bool needsRegistration})> verifyOtp({
    required String phone10Digits,
    required String otp,
  }) async {
    try {
      final response = authMode.value == 'email'
          ? await _authService.verifyEmailOtp(email: phone10Digits, otp: otp)
          : await _authService.verifySmsOtp(phone: phone10Digits, otp: otp);

      if (Get.isRegistered<GetStorage>()) {
        await Get.find<GetStorage>().write(
          StorageKeys.userRole,
          selectedRole.value,
        );
      }

      final needsRegistration = _extractNeedsRegistration(response.data);
      return (error: null, needsRegistration: needsRegistration);
    } on ApiException catch (e) {
      return (error: e.message, needsRegistration: false);
    } catch (e) {
      return (error: e.toString(), needsRegistration: false);
    }
  }

  bool _extractNeedsRegistration(dynamic data) {
    if (data is Map<String, dynamic>) {
      final payload =
          data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data;
      if (payload['isNewUser'] == true || payload['needsRegistration'] == true) {
        return true;
      }
      final user = payload['user'];
      if (user is Map<String, dynamic>) {
        final name = user['name']?.toString().trim() ?? '';
        return name.isEmpty;
      }
    }
    return true;
  }

  void navigateAfterVerification({
    required String phone10Digits,
    required bool needsRegistration,
  }) {
    final isMerchant = selectedRole.value == 'merchant';
    if (needsRegistration) {
      Get.toNamed(
        isMerchant ? AppRoutes.storeRegistration : AppRoutes.register,
        arguments: {
          'phoneNumber': phone10Digits,
          'role': selectedRole.value,
        },
      );
    } else {
      Get.offAllNamed(
        isMerchant ? AppRoutes.merchantDashboard : AppRoutes.home,
      );
    }
  }
}
