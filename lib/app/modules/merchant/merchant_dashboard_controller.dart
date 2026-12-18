import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/store_api_service.dart';

/// Shared GetX controller for Merchant Onboarding, Dashboard, Analytics & Store Profile.
class MerchantDashboardController extends GetxController {
  static const String _storeStorageKey = 'merchant_store_profile';

  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;

  // Store & Owner info
  final storeId = ''.obs;
  final ownerName = 'Merchant'.obs;
  final storeName = 'My Store'.obs;
  final storeAddress = ''.obs;
  final storePhone = ''.obs;
  final storeEmail = ''.obs;
  final storeCategory = ''.obs;
  final storeTimings = '8:00 AM - 11:00 PM'.obs;
  final storeImageUrl = ''.obs;
  final storeRating = '0.0'.obs;
  final storeReviews = '0 reviews'.obs;
  final isStoreOpen = true.obs;
  final isVerified = false.obs;
  final subscriptionPlan = ''.obs;

  // Store QR
  final isLoadingQr = false.obs;
  final qrCodeData = ''.obs;

  // Dashboard & Analytics metrics
  final selectedRange = '7 Days'.obs;
  final todaySales = '₹0'.obs;
  final todayOrdersCount = '0'.obs;
  final todayCustomersCount = '0'.obs;
  final growthLabel = ''.obs;
  final ordersTrend = ''.obs;
  final chartSeries = <double>[].obs;
  final chartLabels =
      <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].obs;
  final recentOrders = <Map<String, dynamic>>[].obs;
  final topDeals = <Map<String, dynamic>>[].obs;

  bool get _hasAuthToken {
    if (Get.isRegistered<AuthApiService>()) {
      return Get.find<AuthApiService>().isLoggedIn;
    }
    final token = GetStorage(StorageKeys.boxName).read<String>(
      StorageKeys.accessToken,
    );
    return token != null && token.isNotEmpty;
  }

  @override
  void onInit() {
    super.onInit();
    _loadCachedStore();
    if (_hasAuthToken) {
      loadAnalytics();
    }
  }

  void _loadCachedStore() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final user = box.read<dynamic>(StorageKeys.userProfile);
      if (user is Map) {
        final uName = (user['name'] ?? user['fullName'] ?? '').toString().trim();
        if (uName.isNotEmpty) ownerName.value = uName;
        final uPhone = (user['phone'] ?? '').toString().trim();
        if (uPhone.isNotEmpty) storePhone.value = uPhone;
        final uEmail = (user['email'] ?? '').toString().trim();
        if (uEmail.isNotEmpty) storeEmail.value = uEmail;
        final sId = (user['storeId'] ??
                (user['store'] is Map ? user['store']['id'] : null) ??
                '')
            .toString()
            .trim();
        if (sId.isNotEmpty) storeId.value = sId;
        if (user['store'] is Map) {
          _applyStoreMap(Map<String, dynamic>.from(user['store'] as Map));
        }
      }
      final cachedStore = box.read<dynamic>(_storeStorageKey);
      if (cachedStore is Map) {
        _applyStoreMap(Map<String, dynamic>.from(cachedStore));
      }
    } catch (_) {}
  }

  void _applyStoreMap(Map<String, dynamic> map) {
    final id = (map['id'] ?? map['_id'] ?? map['storeId'] ?? '').toString().trim();
    if (id.isNotEmpty) storeId.value = id;
    final sName = (map['storeName'] ?? map['name'] ?? '').toString().trim();
    if (sName.isNotEmpty) storeName.value = sName;
    final oName = (map['ownerName'] ?? '').toString().trim();
    if (oName.isNotEmpty) ownerName.value = oName;
    final addr = (map['address'] ?? '').toString().trim();
    if (addr.isNotEmpty) storeAddress.value = addr;
    final phone = (map['phone'] ?? map['mobile'] ?? '').toString().trim();
    if (phone.isNotEmpty) storePhone.value = phone;
    final email = (map['email'] ?? '').toString().trim();
    if (email.isNotEmpty) storeEmail.value = email;
    final cat = (map['category'] ?? '').toString().trim();
    if (cat.isNotEmpty) storeCategory.value = cat;
    final timings = (map['timings'] ?? map['openHours'] ?? '').toString().trim();
    if (timings.isNotEmpty) storeTimings.value = timings;
    final plan = (map['subscriptionPlan'] ?? map['plan'] ?? '').toString().trim();
    if (plan.isNotEmpty) subscriptionPlan.value = plan;
    final url = AppNetworkImage.extractUrl(map);
    if (url.isNotEmpty) storeImageUrl.value = url;
    if (map['isOpen'] is bool) isStoreOpen.value = map['isOpen'] as bool;
    if (map['isVerified'] is bool) {
      isVerified.value = map['isVerified'] as bool;
    } else if (map['verified'] is bool) {
      isVerified.value = map['verified'] as bool;
    }
  }

  Future<void> registerStore({
    required String name,
    required String owner,
    required String phone,
    required String email,
    required String category,
    required String address,
  }) async {
    isSaving.value = true;
    errorMessage.value = '';
    try {
      final data = <String, dynamic>{
        if (storeId.value.isNotEmpty) 'id': storeId.value,
        'storeName': name.trim(),
        'ownerName': owner.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'category': category.trim(),
        'address': address.trim(),
        'timings': storeTimings.value,
        'isOpen': true,
      };
      _applyStoreMap(data);
      final box = GetStorage(StorageKeys.boxName);
      await box.write(_storeStorageKey, data);
      if (Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn) {
        await Get.find<AuthApiService>().updateProfile(
          name: owner.trim(),
          email: email.trim().isNotEmpty ? email.trim() : null,
          phone: phone.trim().isNotEmpty ? phone.trim() : null,
          role: 'merchant',
        );
      }
      await loadAnalytics();
    } catch (_) {
      // Cache already updated
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> updateStoreProfile({
    required String name,
    required String address,
    required String phone,
    String? category,
    String? timings,
    String? email,
  }) async {
    isSaving.value = true;
    try {
      final updated = <String, dynamic>{
        if (storeId.value.isNotEmpty) 'id': storeId.value,
        'storeName': name.trim().isEmpty ? storeName.value : name.trim(),
        'ownerName': ownerName.value,
        'address': address.trim(),
        'phone': phone.trim(),
        'email': email?.trim() ?? storeEmail.value,
        'category': (category != null && category.trim().isNotEmpty)
            ? category.trim()
            : storeCategory.value,
        'timings': (timings != null && timings.trim().isNotEmpty)
            ? timings.trim()
            : storeTimings.value,
        'isOpen': isStoreOpen.value,
      };
      _applyStoreMap(updated);
      final box = GetStorage(StorageKeys.boxName);
      await box.write(_storeStorageKey, updated);
      if (Get.isRegistered<StoreApiService>() && _hasAuthToken) {
        await Get.find<StoreApiService>().updateMyStore(
          payload: {
            'name': updated['storeName'],
            'category': updated['category'],
            'openingHours': updated['timings'],
            'address': updated['address'],
            'phone': updated['phone'],
          },
        );
      }
      if (Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn) {
        await Get.find<AuthApiService>().updateProfile(
          name: ownerName.value,
          email: storeEmail.value.isNotEmpty ? storeEmail.value : null,
          phone: phone.trim().isNotEmpty ? phone.trim() : null,
        );
      }
    } catch (_) {
      // Local cache updated
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> uploadStoreImage(
    String filePath, {
    String type = 'bannerImage',
  }) async {
    if (filePath.trim().isEmpty ||
        !Get.isRegistered<StoreApiService>() ||
        !_hasAuthToken) {
      return false;
    }
    isSaving.value = true;
    try {
      final res = await Get.find<StoreApiService>().uploadMerchantStoreImage(
        filePath: filePath,
        type: type,
      );
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        if (payload['store'] is Map<String, dynamic>) {
          _applyStoreMap(payload['store'] as Map<String, dynamic>);
        } else {
          final url = (payload['bannerImage'] ??
                  payload['logo'] ??
                  payload['imageUrl'] ??
                  AppNetworkImage.extractUrl(payload))
              .toString()
              .trim();
          if (url.isNotEmpty) storeImageUrl.value = url;
        }
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  void toggleStoreOpen() {
    isStoreOpen.value = !isStoreOpen.value;
    try {
      final box = GetStorage(StorageKeys.boxName);
      final existing = box.read<dynamic>(_storeStorageKey);
      final map = existing is Map
          ? Map<String, dynamic>.from(existing)
          : <String, dynamic>{};
      map['isOpen'] = isStoreOpen.value;
      box.write(_storeStorageKey, map);
    } catch (_) {}
  }

  Future<void> loadStoreQr() async {
    if (!Get.isRegistered<StoreApiService>() || !_hasAuthToken) return;
    isLoadingQr.value = true;
    try {
      if (storeId.value.isEmpty) {
        await loadAnalytics();
      }
      final targetId = storeId.value.isNotEmpty ? storeId.value : 'me';
      final res = await Get.find<StoreApiService>().getStoreQr(
        storeId: targetId,
      );
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        if (payload['store'] is Map<String, dynamic>) {
          _applyStoreMap(payload['store'] as Map<String, dynamic>);
        }
        final qr = (payload['qrCode'] ??
                payload['qrUrl'] ??
                payload['qrImage'] ??
                payload['qrData'] ??
                payload['code'] ??
                '')
            .toString()
            .trim();
        if (qr.isNotEmpty) {
          qrCodeData.value = qr;
        }
      }
    } catch (_) {
      // Keep fallback QR payload
      if (qrCodeData.value.isEmpty && storeId.value.isNotEmpty) {
        qrCodeData.value = storeId.value;
      }
    } finally {
      isLoadingQr.value = false;
    }
  }

  Future<bool> upgradeSubscription({required String plan}) async {
    if (!Get.isRegistered<StoreApiService>()) return false;
    isSaving.value = true;
    try {
      await Get.find<StoreApiService>().upgradeSubscription(plan: plan);
      subscriptionPlan.value = plan;
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  String _apiRange(String range) {
    switch (range) {
      case '30 Days':
        return '30d';
      case '90 Days':
        return '90d';
      default:
        return '7d';
    }
  }

  void setRange(String range) {
    selectedRange.value = range;
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    if (!Get.isRegistered<StoreApiService>() || !_hasAuthToken) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<StoreApiService>().getMerchantAnalytics(
        range: _apiRange(selectedRange.value),
      );
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        if (payload['store'] is Map<String, dynamic>) {
          _applyStoreMap(payload['store'] as Map<String, dynamic>);
        }
      }
      try {
        final storeRes = await Get.find<StoreApiService>().getMyStore();
        final sData = storeRes.data;
        if (sData is Map<String, dynamic>) {
          final sPayload = sData['data'] is Map<String, dynamic>
              ? sData['data'] as Map<String, dynamic>
              : sData;
          final storeMap = sPayload['store'] is Map<String, dynamic>
              ? sPayload['store'] as Map<String, dynamic>
              : sPayload;
          _applyStoreMap(storeMap);
        }
      } catch (_) {}
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        final sales = payload['todaySales'] ?? payload['totalSales'];
        if (sales != null) {
          final s = sales.toString();
          todaySales.value = s.startsWith('₹') ? s : '₹$s';
        }
        if (payload['ordersCount'] != null || payload['todayOrders'] != null) {
          todayOrdersCount.value =
              (payload['ordersCount'] ?? payload['todayOrders']).toString();
        }
        if (payload['customersCount'] != null) {
          todayCustomersCount.value = payload['customersCount'].toString();
        }
        if (payload['growth'] != null) {
          growthLabel.value = payload['growth'].toString();
        }
        if (payload['ordersGrowth'] != null || payload['ordersTrend'] != null) {
          ordersTrend.value =
              (payload['ordersGrowth'] ?? payload['ordersTrend']).toString();
        }
        if (payload['rating'] != null) {
          storeRating.value = payload['rating'].toString();
        }
        if (payload['reviewCount'] != null) {
          storeReviews.value = '(${payload['reviewCount']} reviews)';
        }
        if (payload['recentOrders'] is List) {
          recentOrders.assignAll(
            (payload['recentOrders'] as List)
                .whereType<Map<String, dynamic>>()
                .toList(),
          );
        }
        if (payload['topDeals'] is List) {
          topDeals.assignAll(
            (payload['topDeals'] as List)
                .whereType<Map<String, dynamic>>()
                .toList(),
          );
        }
        if (payload['chartLabels'] is List) {
          final labels = (payload['chartLabels'] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList();
          if (labels.isNotEmpty) {
            chartLabels.assignAll(labels);
          }
        }
        if (payload['chartSeries'] is List) {
          final raw = (payload['chartSeries'] as List)
              .whereType<num>()
              .map((e) => e.toDouble())
              .toList();
          if (raw.isNotEmpty) {
            final maxVal = raw.reduce((a, b) => a > b ? a : b);
            if (maxVal > 1.0) {
              chartSeries.assignAll(
                raw.map((e) => (e / maxVal).clamp(0.0, 1.0)).toList(),
              );
            } else {
              chartSeries.assignAll(
                raw.map((e) => e.clamp(0.0, 1.0)).toList(),
              );
            }
          } else {
            chartSeries.clear();
          }
        }
      }
    } catch (_) {
      errorMessage.value = 'Unable to load store analytics';
    } finally {
      isLoading.value = false;
    }
  }
}
