import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 05: System Diagnostics & Health Probes.
class HealthApiService extends GetxService {
  final DioClient _client;

  HealthApiService(this._client);

  /// GET /api/v1/health
  Future<Response<dynamic>> checkHealth() {
    return _client.get(ApiConstants.health);
  }

  /// GET /
  Future<Response<dynamic>> getManifest() {
    return _client.get(ApiConstants.root);
  }
}
