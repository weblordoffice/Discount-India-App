import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 11 (Offline Billing & Instant Cashback Ledger) & Module 16 Delivery Dispatch.
class BillApiService extends GetxService {
  final DioClient _client;

  BillApiService(this._client);

  /// GET /api/v1/bills
  Future<Response<dynamic>> getBills({
    String? search,
    String? range,
    int? page,
    int? limit,
  }) {
    return _client.get(
      ApiConstants.bills,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'q': search,
        if (range != null && range.isNotEmpty) 'range': range,
        'page': ?page,
        'limit': ?limit,
      },
    );
  }

  /// POST /api/v1/bills
  Future<Response<dynamic>> createBill({
    required Map<String, dynamic> payload,
  }) {
    return _client.post(
      ApiConstants.bills,
      data: payload,
    );
  }

  /// GET /api/v1/bills/receipt/:billNumber
  Future<Response<dynamic>> getReceipt({required String billNumber}) {
    return _client.get(ApiConstants.billReceipt(billNumber));
  }

  /// PATCH /api/v1/bills/:id/delivery-status
  /// [status] should be one of: `preparing`, `dispatched`, `delivered`.
  Future<Response<dynamic>> updateDeliveryStatus({
    required String billId,
    required String status,
  }) {
    return _client.patch(
      ApiConstants.billDeliveryStatus(billId),
      data: {'deliveryStatus': status},
    );
  }
}
