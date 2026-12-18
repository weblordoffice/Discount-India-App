import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Home Screen Banners API (Admin-controlled customer showcase banners).
class BannerApiService extends GetxService {
  final DioClient _client;

  BannerApiService(this._client);

  /// GET /api/v1/banners?placement=home_top|home_middle|home_bottom
  Future<Response<dynamic>> getBanners({String? placement}) {
    return _client.get(
      ApiConstants.banners,
      queryParameters: {
        if (placement != null && placement.isNotEmpty) 'placement': placement,
      },
    );
  }

  /// POST /api/v1/banners/:id/click
  Future<Response<dynamic>> trackBannerClick({required String bannerId}) {
    return _client.post(ApiConstants.bannerClick(bannerId));
  }
}
