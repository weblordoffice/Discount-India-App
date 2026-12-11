import 'dart:async';

import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';

/// Manages the splash screen timer and navigates smoothly to Choose Role.
class SplashController extends GetxController {
  Timer? _navigationTimer;

  @override
  void onInit() {
    super.onInit();
    _navigationTimer = Timer(const Duration(milliseconds: 2600), () {
      Get.offNamed(AppRoutes.chooseRole);
    });
  }

  @override
  void onClose() {
    _navigationTimer?.cancel();
    super.onClose();
  }
}
