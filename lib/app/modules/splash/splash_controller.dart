import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/network/api_exception.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/health_api_service.dart';
import '../../core/services/push_notification_service.dart';
import '../../routes/app_routes.dart';

/// Runs non-blocking startup probes and session resolution while [SplashView] animates.
class SplashController extends GetxController {
  final HealthApiService _healthService = Get.find<HealthApiService>();

  final resolvedNextRoute = AppRoutes.chooseRole.obs;

  @override
  void onReady() {
    super.onReady();
    _warmUpHealthProbe();
    _resolveSession();
  }

  Future<void> _warmUpHealthProbe() async {
    try {
      await _healthService.checkHealth();
    } catch (e) {
      debugPrint('Startup health probe skipped/failed: $e');
    }
  }

  Future<void> _resolveSession() async {
    if (!Get.isRegistered<AuthApiService>()) return;
    final authService = Get.find<AuthApiService>();
    if (!authService.isLoggedIn) {
      resolvedNextRoute.value = AppRoutes.chooseRole;
      return;
    }

    try {
      await authService.getMe();
      _syncPushToken();
      resolvedNextRoute.value = _routeForSavedRole();
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await authService.logout();
        resolvedNextRoute.value = AppRoutes.chooseRole;
      } else {
        resolvedNextRoute.value = _routeForSavedRole();
      }
    } catch (_) {
      resolvedNextRoute.value = _routeForSavedRole();
    }
  }

  void _syncPushToken() {
    Future<void>.microtask(() async {
      try {
        if (Get.isRegistered<PushNotificationService>()) {
          await Get.find<PushNotificationService>().syncToken();
        }
      } catch (_) {}
    });
  }

  String _routeForSavedRole() {
    if (Get.isRegistered<GetStorage>()) {
      final role = Get.find<GetStorage>().read<String>(StorageKeys.userRole);
      if (role == 'merchant') return AppRoutes.merchantDashboard;
    }
    return AppRoutes.home;
  }
}
