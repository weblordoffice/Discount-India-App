import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 14: Auto Restock Reminders.
class ReminderApiService extends GetxService {
  final DioClient _client;

  ReminderApiService(this._client);

  /// POST /api/v1/reminders
  Future<Response<dynamic>> createReminder({
    required String itemName,
    required int intervalDays,
    String? productId,
  }) {
    return _client.post(
      ApiConstants.reminders,
      data: {
        'itemName': itemName,
        'intervalDays': intervalDays,
        if (productId != null && productId.isNotEmpty) 'productId': productId,
      },
    );
  }

  /// GET /api/v1/reminders
  Future<Response<dynamic>> getReminders() {
    return _client.get(ApiConstants.reminders);
  }

  /// PATCH /api/v1/reminders/:id/restocked
  Future<Response<dynamic>> markRestocked({required String reminderId}) {
    return _client.patch(ApiConstants.reminderRestocked(reminderId));
  }
}
