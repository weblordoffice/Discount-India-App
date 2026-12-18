import 'package:dio/dio.dart';

/// Normalized API exception parsed from [DioException] or unexpected errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your internet.',
        );
      case DioExceptionType.sendTimeout:
        return const ApiException(
          message: 'Request send timed out. Please try again.',
        );
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Server took too long to respond. Please try again.',
        );
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Response processing timed out. Please try again.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Invalid SSL certificate from server.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request was cancelled.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection or unable to reach server.',
        );
      case DioExceptionType.badResponse:
        return ApiException(
          message: _extractMessage(responseData, statusCode),
          statusCode: statusCode,
          data: responseData,
        );
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message ?? 'Unexpected network error occurred.',
          statusCode: statusCode,
          data: responseData,
        );
    }
  }

  static String _extractMessage(dynamic data, int? statusCode) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'] ?? data['detail'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString();
      }
    }

    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Session expired or unauthorized. Please login again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'Requested resource was not found.';
      case 422:
        return 'Validation failed. Please verify the submitted fields.';
      case 429:
        return 'Too many requests. Please wait a moment and try again.';
      case 500:
      case 502:
      case 503:
        return 'Server error ($statusCode). Please try again later.';
      default:
        return 'Request failed${statusCode != null ? ' ($statusCode)' : ''}.';
    }
  }

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}
