import 'dart:async';

import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/custom_snackbar.dart';

class CustomerOtpController extends GetxController {
  late final bool isMobile;
  late final String target;
  late final bool goToHomeAfterVerify;

  final RxString otpCode = ''.obs;
  final RxInt secondsRemaining = 45.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    isMobile = args['isMobile'] as bool? ?? false;
    target = args['target'] as String? ??
        (isMobile ? '+91 98765 43210' : 'john@example.com');
    goToHomeAfterVerify = args['goToHome'] as bool? ?? true;
    _startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _startTimer() {
    _timer?.cancel();
    secondsRemaining.value = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value <= 1) {
        secondsRemaining.value = 0;
        timer.cancel();
      } else {
        secondsRemaining.value--;
      }
    });
  }

  String get formattedTimer {
    final s = secondsRemaining.value.toString().padLeft(2, '0');
    return '00:$s';
  }

  void resendOtp() {
    if (secondsRemaining.value > 0) return;
    _startTimer();
    CustomSnackbar.info('A fresh 6-digit code was sent to $target.');
  }

  void verify() {
    if (otpCode.value.length < 6) {
      CustomSnackbar.warning(
        'Please enter all 6 digits of your verification code.',
        title: 'Incomplete OTP',
      );
      return;
    }

    CustomSnackbar.success(
      'Verification successful! Welcome to Discount App.',
      title: 'Verified',
    );
    if (goToHomeAfterVerify) {
      Get.offAllNamed(AppRoutes.customerMain);
    } else {
      Get.toNamed(AppRoutes.customerRegister);
    }
  }
}
