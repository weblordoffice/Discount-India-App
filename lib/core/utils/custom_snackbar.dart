import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

enum SnackbarType { success, error, warning, info }

/// Reusable floating GetX snackbar with consistent styling and smooth motion.
abstract final class CustomSnackbar {
  static void show({
    required String title,
    required String message,
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.TOP,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    final (Color accent, Color bgTint, IconData icon) = switch (type) {
      SnackbarType.success => (
        AppColors.success,
        const Color(0xFFF0FDF4),
        Icons.check_circle_rounded,
      ),
      SnackbarType.error => (
        AppColors.error,
        const Color(0xFFFEF2F2),
        Icons.error_rounded,
      ),
      SnackbarType.warning => (
        AppColors.warning,
        const Color(0xFFFFFBEB),
        Icons.warning_amber_rounded,
      ),
      SnackbarType.info => (
        AppColors.info,
        const Color(0xFFEFF6FF),
        Icons.info_rounded,
      ),
    };

    Get.snackbar(
      title,
      message,
      snackPosition: position,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 16,
      backgroundColor: bgTint,
      borderColor: accent.withValues(alpha: 0.35),
      borderWidth: 1.2,
      colorText: AppColors.textPrimary,
      duration: duration,
      animationDuration: const Duration(milliseconds: 350),
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      boxShadows: [
        BoxShadow(
          color: accent.withValues(alpha: 0.14),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
      icon: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: accent, size: 22),
      ),
      titleText: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  static void success(String message, {String title = 'Success'}) =>
      show(title: title, message: message, type: SnackbarType.success);

  static void error(String message, {String title = 'Error'}) =>
      show(title: title, message: message, type: SnackbarType.error);

  static void warning(String message, {String title = 'Notice'}) =>
      show(title: title, message: message, type: SnackbarType.warning);

  static void info(String message, {String title = 'Info'}) =>
      show(title: title, message: message, type: SnackbarType.info);
}
