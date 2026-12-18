import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;
import 'package:get_storage/get_storage.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/storage_keys.dart';
import '../../core/network/dio_client.dart';
import '../../core/services/push_notification_service.dart';
import '../../modules/notifications/notifications_controller.dart';

/// Module 06: Customer & Merchant Authentication Suite (Resend + SMS OTP + Password).
class AuthApiService extends GetxService {
  final DioClient _client;
  final GetStorage _storage;

  AuthApiService(this._client, this._storage);

  String? get savedToken => _storage.read<String>(StorageKeys.accessToken);

  bool get isLoggedIn => savedToken != null && savedToken!.isNotEmpty;

  /// POST /api/v1/auth/email-otp/send
  Future<Response<dynamic>> sendEmailOtp({required String email}) {
    return _client.post(
      ApiConstants.sendEmailOtp,
      data: {'email': email},
    );
  }

  /// POST /api/v1/auth/email-otp/verify
  Future<Response<dynamic>> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _client.post(
      ApiConstants.verifyEmailOtp,
      data: {'email': email, 'otp': otp},
    );
    _persistTokenIfPresent(response.data);
    return response;
  }

  /// POST /api/v1/auth/send-otp
  Future<Response<dynamic>> sendSmsOtp({required String phone}) {
    return _client.post(
      ApiConstants.sendSmsOtp,
      data: {'phone': phone},
    );
  }

  /// POST /api/v1/auth/verify-otp
  Future<Response<dynamic>> verifySmsOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await _client.post(
      ApiConstants.verifySmsOtp,
      data: {'phone': phone, 'otp': otp},
    );
    _persistTokenIfPresent(response.data);
    return response;
  }

  /// POST /api/v1/auth/register
  Future<Response<dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    final response = await _client.post(
      ApiConstants.register,
      data: {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'role': role,
      },
    );
    _persistTokenIfPresent(response.data);
    return response;
  }

  /// POST /api/v1/auth/login
  Future<Response<dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    _persistTokenIfPresent(response.data);
    return response;
  }

  /// GET /api/v1/auth/me
  Future<Response<dynamic>> getMe() async {
    final response = await _client.get(ApiConstants.me);
    _persistUserIfPresent(response.data);
    return response;
  }

  /// PUT /api/v1/auth/profile
  Future<Response<dynamic>> updateProfile({
    required String name,
    String? email,
    String? city,
    String? referralCode,
    String? phone,
    String? role,
    String? profilePic,
  }) async {
    final payload = <String, dynamic>{
      'name': name,
      if (email != null && email.isNotEmpty) 'email': email,
      if (city != null && city.isNotEmpty) 'city': city,
      if (referralCode != null && referralCode.isNotEmpty)
        'referralCode': referralCode,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (role != null && role.isNotEmpty) 'role': role,
      if (profilePic != null && profilePic.isNotEmpty) 'profilePic': profilePic,
    };
    final response = await _client.put(ApiConstants.authProfile, data: payload);
    _persistUserIfPresent(response.data);
    return response;
  }

  /// POST /api/v1/auth/profile-pic
  Future<Response<dynamic>> uploadProfilePic({required String filePath}) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    final response = await _client.post(
      ApiConstants.authProfilePic,
      data: formData,
    );
    _persistUserIfPresent(response.data);
    return response;
  }

  Future<void> logout() async {
    if (Get.isRegistered<PushNotificationService>()) {
      try {
        await Get.find<PushNotificationService>().unregister();
      } catch (_) {}
    }
    await _storage.remove(StorageKeys.accessToken);
    await _storage.remove(StorageKeys.userProfile);
    await _storage.remove(StorageKeys.userRole);
  }

  void _persistTokenIfPresent(dynamic data) {
    if (data is Map<String, dynamic>) {
      final token = data['token'] ??
          data['accessToken'] ??
          (data['data'] is Map ? data['data']['token'] : null);
      if (token is String && token.isNotEmpty) {
        _storage.write(StorageKeys.accessToken, token);
        _syncPushTokenAfterLogin();
      }
      _persistUserIfPresent(data);
    }
  }

  void _syncPushTokenAfterLogin() {
    Future<void>.microtask(() async {
      try {
        if (Get.isRegistered<PushNotificationService>()) {
          await Get.find<PushNotificationService>().syncToken();
        }
        if (Get.isRegistered<NotificationsController>()) {
          await Get.find<NotificationsController>().refreshNotifications();
        }
      } catch (_) {}
    });
  }

  void _persistUserIfPresent(dynamic data) {
    if (data is Map<String, dynamic>) {
      final payload = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      final user = payload['user'] is Map<String, dynamic>
          ? payload['user'] as Map<String, dynamic>
          : (payload.containsKey('id') || payload.containsKey('phone')
              ? payload
              : null);
      if (user != null) {
        _storage.write(StorageKeys.userProfile, user);
        final existingRole = _storage.read<String>(StorageKeys.userRole);
        final role = user['role']?.toString().trim().toLowerCase();
        if (role != null && role.isNotEmpty) {
          if (existingRole != 'merchant' || role == 'merchant') {
            _storage.write(StorageKeys.userRole, role);
          }
        }
      }
    }
  }
}
