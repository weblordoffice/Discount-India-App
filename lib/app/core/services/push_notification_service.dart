import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../firebase_options.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/notification_api_service.dart';
import '../../modules/notifications/notifications_controller.dart';
import '../../routes/app_routes.dart';
import '../constants/storage_keys.dart';

/// Handles FCM messages when the app is in the background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Background isolate cannot always initialize Firebase; ignore safely.
  }
}

/// Registers the device FCM token with the backend after login and removes it
/// on logout. Safely no-ops on unsupported platforms (web, desktop, tests).
class PushNotificationService extends GetxService {
  final GetStorage _storage;
  final NotificationApiService _api;

  PushNotificationService(this._storage, this._api);

  final permissionGranted = false.obs;

  bool _initialized = false;
  bool _firebaseReady = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _platformName =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  bool get _isLoggedIn {
    if (Get.isRegistered<AuthApiService>()) {
      return Get.find<AuthApiService>().isLoggedIn;
    }
    final token = _storage.read<String>(StorageKeys.accessToken);
    return token != null && token.isNotEmpty;
  }

  Future<void> initialize() async {
    if (_initialized || !isSupported) return;
    _initialized = true;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firebaseReady = true;
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      permissionGranted.value =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      // Standard FCM token is required by the backend push endpoint.
      // ignore: deprecated_member_use
      _tokenRefreshSub = messaging.onTokenRefresh.listen((token) {
        _storage.write(StorageKeys.fcmToken, token);
        if (_isLoggedIn) {
          unawaited(_registerToken(token));
        }
      });
      _foregroundSub = FirebaseMessaging.onMessage.listen(
        _handleIncomingMessage,
      );
      _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _handleIncomingMessage,
      );

      if (_isLoggedIn) {
        await syncToken();
      }
    } catch (e) {
      debugPrint('Push notification setup skipped: $e');
    }
  }

  /// Gets the current FCM token and registers it with the backend if logged in.
  Future<void> syncToken() async {
    if (!isSupported || !_isLoggedIn) return;
    if (!_firebaseReady) {
      await initialize();
      if (!_firebaseReady) return;
    }
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _storage.write(StorageKeys.fcmToken, token);
        await _registerToken(token);
      }
    } catch (e) {
      debugPrint('FCM token sync skipped: $e');
    }
  }

  /// Removes the stored device token from the backend (call before logout).
  Future<void> unregister() async {
    final token = _storage.read<String>(StorageKeys.fcmToken);
    if (token == null || token.isEmpty) return;
    try {
      await _api.unregisterToken(token: token);
    } catch (e) {
      debugPrint('FCM token unregister skipped: $e');
    } finally {
      await _storage.remove(StorageKeys.fcmToken);
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      final role = _storage.read<String>(StorageKeys.userRole);
      await _api.registerToken(
        token: token,
        platform: _platformName,
        role: role,
      );
    } catch (e) {
      debugPrint('FCM token register failed: $e');
    }
  }

  void _handleIncomingMessage(RemoteMessage message) {
    final notification = message.notification;
    final title = notification?.title ??
        message.data['title']?.toString() ??
        'Discount India';
    final body = notification?.body ??
        message.data['body']?.toString() ??
        message.data['message']?.toString() ??
        '';
    final type =
        message.data['type']?.toString().toLowerCase() == 'offers'
            ? 'Offers'
            : 'Updates';

    final controller = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController(), permanent: true);
    controller.addNotification(title: title, sub: body, type: type);

    if (Get.context != null) {
      Get.snackbar(
        title,
        body.isNotEmpty ? body : 'Tap to view notification',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        onTap: (_) => Get.toNamed(AppRoutes.notifications),
      );
    }
  }

  @override
  void onClose() {
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    _openedSub?.cancel();
    super.onClose();
  }
}
