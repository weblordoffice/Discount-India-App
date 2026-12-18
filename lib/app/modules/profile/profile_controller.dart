import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/wallet_api_service.dart';
import '../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final isLoading = false.obs;
  final userName = 'Customer'.obs;
  final userSubtitle = ''.obs;
  final walletBalance = '₹0'.obs;
  final avatarUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromCache();
    loadProfile();
  }

  void _loadFromCache() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final cached = box.read<dynamic>(StorageKeys.userProfile);
      if (cached is Map) {
        _applyUserMap(Map<String, dynamic>.from(cached));
      }
    } catch (_) {}
  }

  Future<void> loadProfile() async {
    if (!Get.isRegistered<AuthApiService>()) return;
    final auth = Get.find<AuthApiService>();
    if (!auth.isLoggedIn) return;

    isLoading.value = true;
    try {
      final res = await auth.getMe();
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final user = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : (data['user'] is Map<String, dynamic>
                ? data['user'] as Map<String, dynamic>
                : data);
        _applyUserMap(user);
      }
      if (Get.isRegistered<WalletApiService>()) {
        try {
          final wRes = await Get.find<WalletApiService>().getWallet();
          final wData = wRes.data;
          if (wData is Map<String, dynamic>) {
            final payload = wData['data'] is Map<String, dynamic>
                ? wData['data'] as Map<String, dynamic>
                : wData;
            final walletMap = payload['wallet'] is Map<String, dynamic>
                ? payload['wallet'] as Map<String, dynamic>
                : payload;
            final bal = walletMap['balance'] ??
                walletMap['walletBalance'] ??
                walletMap['availableBalance'] ??
                payload['balance'];
            if (bal != null) {
              final s = bal.toString();
              walletBalance.value = s.startsWith('₹') ? s : '₹$s';
            }
          }
        } catch (_) {}
      }
    } catch (_) {
      // Keep cached profile when offline
    } finally {
      isLoading.value = false;
    }
  }

  void _applyUserMap(Map<String, dynamic> map) {
    final name = (map['name'] ?? map['fullName'] ?? '').toString().trim();
    if (name.isNotEmpty) {
      userName.value = name;
    }
    final email = (map['email'] ?? '').toString().trim();
    final phone = (map['phone'] ?? '').toString().trim();
    if (email.isNotEmpty) {
      userSubtitle.value = email;
    } else if (phone.isNotEmpty) {
      userSubtitle.value = phone;
    }
    final walletMap = map['wallet'] is Map<String, dynamic>
        ? map['wallet'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final balance = walletMap['balance'] ??
        walletMap['walletBalance'] ??
        map['walletBalance'] ??
        map['balance'];
    if (balance != null) {
      final s = balance.toString();
      walletBalance.value = s.startsWith('₹') ? s : '₹$s';
    }
    final url = AppNetworkImage.extractUrl(map);
    if (url.isNotEmpty) {
      avatarUrl.value = url;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty) return false;
    isLoading.value = true;
    try {
      if (Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn) {
        await Get.find<AuthApiService>().updateProfile(
          name: trimmedName,
          email: trimmedEmail.isNotEmpty ? trimmedEmail : null,
        );
      }
      userName.value = trimmedName;
      if (trimmedEmail.isNotEmpty) {
        userSubtitle.value = trimmedEmail;
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (Get.isRegistered<AuthApiService>()) {
      await Get.find<AuthApiService>().logout();
    }
    Get.offAllNamed(AppRoutes.chooseRole);
  }
}
