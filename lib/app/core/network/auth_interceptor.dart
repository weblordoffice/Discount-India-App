import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

import '../constants/storage_keys.dart';

/// Injects the stored JWT Bearer token into outgoing requests and handles 401s.
class AuthInterceptor extends Interceptor {
  final GetStorage storage;
  final void Function()? onUnauthorized;

  AuthInterceptor({
    required this.storage,
    this.onUnauthorized,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = storage.read<String>(StorageKeys.accessToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      storage.remove(StorageKeys.accessToken);
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}
