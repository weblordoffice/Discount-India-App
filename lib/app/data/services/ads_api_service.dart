import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 17: Local Store Advertisements & Banners.
class AdsApiService extends GetxService {
  final DioClient _client;

  AdsApiService(this._client);

  /// POST /api/v1/ads
  Future<Response<dynamic>> createAd({
    required Map<String, dynamic> payload,
  }) {
    return _client.post(
      ApiConstants.ads,
      data: payload,
    );
  }

  /// GET /api/v1/ads/active
  Future<Response<dynamic>> getActiveAds({
    double? latitude,
    double? longitude,
    double? radiusKm,
  }) {
    return _client.get(
      ApiConstants.activeAds,
      queryParameters: {
        'latitude': ?latitude,
        'longitude': ?longitude,
        'radiusKm': ?radiusKm,
      },
    );
  }

  /// POST /api/v1/ads/:id/click
  Future<Response<dynamic>> trackAdClick({required String adId}) {
    return _client.post(ApiConstants.adClick(adId));
  }
}
