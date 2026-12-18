import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 18: Online Affiliate Deals & Festival Events.
class AffiliateApiService extends GetxService {
  final DioClient _client;

  AffiliateApiService(this._client);

  /// GET /api/v1/affiliate/deals
  Future<Response<dynamic>> getAffiliateDeals({
    String? category,
    String? platform,
  }) {
    return _client.get(
      ApiConstants.affiliateDeals,
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (platform != null && platform.isNotEmpty) 'platform': platform,
      },
    );
  }

  /// GET /api/v1/affiliate/festivals
  Future<Response<dynamic>> getFestivals() {
    return _client.get(ApiConstants.affiliateFestivals);
  }
}
