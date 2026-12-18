import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 21: Firebase Cloud Messaging device token registration.
class NotificationApiService extends GetxService {
  final DioClient _client;

  NotificationApiService(this._client);

  /// POST /api/v1/notifications/register-token
  Future<Response<dynamic>> registerToken({
    required String token,
    required String platform,
    String? role,
  }) {
    return _client.post(
      ApiConstants.notificationsRegisterToken,
      data: {
        'token': token,
        'fcmToken': token,
        'platform': platform,
        'deviceType': platform,
        if (role != null && role.isNotEmpty) 'role': role,
      },
    );
  }

  /// DELETE /api/v1/notifications/unregister-token
  Future<Response<dynamic>> unregisterToken({required String token}) {
    return _client.delete(
      ApiConstants.notificationsUnregisterToken,
      data: {'token': token, 'fcmToken': token},
    );
  }

  /// GET /api/v1/notifications
  Future<Response<dynamic>> getNotifications() {
    return _client.get(ApiConstants.notifications);
  }

  /// PUT /api/v1/notifications/:id/read
  Future<Response<dynamic>> markAsRead({required String id}) {
    return _client.put(ApiConstants.notificationRead(id));
  }

  /// PUT /api/v1/notifications/read-all
  Future<Response<dynamic>> markAllAsRead() {
    return _client.put(ApiConstants.notificationsReadAll);
  }

  /// POST /api/v1/notifications/test
  Future<Response<dynamic>> sendTestPush() {
    return _client.post(ApiConstants.notificationsTest);
  }

  /// DELETE /api/v1/notifications/:id
  Future<Response<dynamic>> deleteNotification({required String id}) {
    return _client.delete(ApiConstants.notificationById(id));
  }

  /// DELETE /api/v1/notifications/clear-all
  Future<Response<dynamic>> clearAllNotifications() {
    return _client.delete(ApiConstants.notificationsClearAll);
  }
}
