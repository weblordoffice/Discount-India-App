import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 09: Price Comparison & AI Recommendation Engine.
class CompareApiService extends GetxService {
  final DioClient _client;

  CompareApiService(this._client);

  /// GET /api/v1/compare/product
  Future<Response<dynamic>> compareProduct({
    String? productId,
    String? barcode,
    String? query,
    double? latitude,
    double? longitude,
  }) {
    return _client.get(
      ApiConstants.compareProduct,
      queryParameters: {
        if (productId != null && productId.isNotEmpty) 'productId': productId,
        if (barcode != null && barcode.isNotEmpty) 'barcode': barcode,
        if (query != null && query.isNotEmpty) 'q': query,
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );
  }

  /// POST /api/v1/compare/ai-assistant
  Future<Response<dynamic>> aiAssistant({
    required String query,
    double? latitude,
    double? longitude,
    double? budget,
  }) {
    return _client.post(
      ApiConstants.aiAssistant,
      data: {
        'query': query,
        'prompt': query,
        'latitude': ?latitude,
        'longitude': ?longitude,
        'budget': ?budget,
      },
    );
  }
}
