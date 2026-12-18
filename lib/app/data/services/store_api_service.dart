import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 07 (Geo-Shopping & Nearby Store Discovery) & Module 16 (Merchant Operations).
class StoreApiService extends GetxService {
  final DioClient _client;

  StoreApiService(this._client);

  /// GET /api/v1/stores/nearby
  Future<Response<dynamic>> getNearbyStores({
    required double longitude,
    required double latitude,
    double radiusKm = 10,
  }) {
    return _client.get(
      ApiConstants.nearbyStores,
      queryParameters: {
        'longitude': longitude,
        'latitude': latitude,
        'radiusKm': radiusKm,
      },
    );
  }

  /// GET /api/v1/stores/:id/qr
  Future<Response<dynamic>> getStoreQr({required String storeId}) {
    return _client.get(ApiConstants.storeQr(storeId));
  }

  /// GET /api/v1/stores/merchant/analytics
  Future<Response<dynamic>> getMerchantAnalytics({String? range}) {
    return _client.get(
      ApiConstants.merchantAnalytics,
      queryParameters: {
        if (range != null && range.isNotEmpty) 'range': range,
      },
    );
  }

  /// POST /api/v1/stores/subscription
  Future<Response<dynamic>> upgradeSubscription({
    required String plan,
    Map<String, dynamic>? extra,
  }) {
    return _client.post(
      ApiConstants.storeSubscription,
      data: {'plan': plan, ...?extra},
    );
  }
}
