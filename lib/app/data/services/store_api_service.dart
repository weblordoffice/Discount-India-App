import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;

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

  /// GET /api/v1/stores/merchant/my-store
  Future<Response<dynamic>> getMyStore() {
    return _client.get(ApiConstants.merchantMyStore);
  }

  /// PUT /api/v1/stores/merchant/my-store
  Future<Response<dynamic>> updateMyStore({
    required Map<String, dynamic> payload,
  }) {
    return _client.put(ApiConstants.merchantMyStore, data: payload);
  }

  /// POST /api/v1/stores/merchant/upload-image
  /// [type] can be `'logo'` or `'bannerImage'`.
  Future<Response<dynamic>> uploadMerchantStoreImage({
    required String filePath,
    String type = 'bannerImage',
  }) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
      'type': type,
    });
    return _client.post(ApiConstants.merchantUploadStoreImage, data: formData);
  }

  /// POST /api/v1/stores/:id/upload-image
  Future<Response<dynamic>> uploadStoreImageById({
    required String storeId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    return _client.post(ApiConstants.storeUploadImage(storeId), data: formData);
  }
}
