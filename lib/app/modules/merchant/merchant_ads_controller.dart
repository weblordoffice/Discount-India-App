import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../data/services/ads_api_service.dart';
import '../../data/services/auth_api_service.dart';
import '../../routes/app_routes.dart';
import 'merchant_dashboard_controller.dart';

/// GetX controller for Merchant Ad Campaigns & Promotions.
class MerchantAdsController extends GetxController {
  static const String _adsCacheKey = 'merchant_ads_cache';

  final isLoading = false.obs;
  final isCreating = false.obs;
  final errorMessage = ''.obs;
  final selectedTab = 'Active'.obs;
  final campaigns = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedAds();
    loadCampaigns();
  }

  void _loadCachedAds() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final raw = box.read<dynamic>(_adsCacheKey);
      if (raw is List) {
        campaigns.assignAll(
          raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (_) {}
  }

  void _saveCachedAds() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      box.write(_adsCacheKey, campaigns.take(30).toList());
    } catch (_) {}
  }

  String _resolveStatus(Map<String, dynamic> ad) {
    final explicit = (ad['status'] ?? '').toString().trim();
    if (explicit.isNotEmpty) {
      final lower = explicit.toLowerCase();
      if (lower == 'active' || lower == 'running') return 'Active';
      if (lower == 'expired' || lower == 'inactive' || lower == 'ended') {
        return 'Expired';
      }
    }
    if (ad['isActive'] is bool) {
      return (ad['isActive'] as bool) ? 'Active' : 'Expired';
    }
    final validTillRaw = (ad['validTill'] ?? ad['endDate'] ?? '').toString();
    final dt = DateTime.tryParse(validTillRaw);
    if (dt != null && dt.isBefore(DateTime.now())) {
      return 'Expired';
    }
    return 'Active';
  }

  List<Map<String, dynamic>> get filteredCampaigns {
    final tab = selectedTab.value;
    if (tab == 'All') return campaigns;
    return campaigns.where((c) => _resolveStatus(c) == tab).toList();
  }

  Future<void> loadCampaigns() async {
    if (!Get.isRegistered<AdsApiService>()) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<AdsApiService>().getActiveAds();
      final data = res.data;
      List<dynamic> rawList = const [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['ads'] is List) {
          rawList = data['ads'] as List;
        } else if (data['data'] is List) {
          rawList = data['data'] as List;
        } else if (data['data'] is Map && data['data']['ads'] is List) {
          rawList = data['data']['ads'] as List;
        }
      }
      if (rawList.isNotEmpty) {
        campaigns.assignAll(
          rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
        _saveCachedAds();
      }
    } catch (_) {
      errorMessage.value = 'Unable to load ad campaigns';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createCampaign({
    required String title,
    required String description,
    required DateTime validTill,
  }) async {
    if (title.trim().isEmpty || description.trim().isEmpty || isCreating.value) {
      return;
    }
    isCreating.value = true;
    try {
      final storeId = Get.isRegistered<MerchantDashboardController>()
          ? Get.find<MerchantDashboardController>().storeId.value
          : '';
      final payload = <String, dynamic>{
        'title': title.trim(),
        'description': description.trim(),
        'offer': description.trim(),
        'validTill': validTill.toIso8601String(),
        if (storeId.isNotEmpty) 'storeId': storeId,
      };
      Map<String, dynamic> created = {
        'title': title.trim(),
        'offer': description.trim(),
        'status': 'Active',
        'impressions': '0',
        'clicks': '0',
        'ctr': '0.0%',
      };
      var synced = false;
      final loggedIn = Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn;
      try {
        if (loggedIn && Get.isRegistered<AdsApiService>()) {
          final res = await Get.find<AdsApiService>().createAd(payload: payload);
          final data = res.data;
          if (data is Map<String, dynamic>) {
            final inner = data['ad'] is Map<String, dynamic>
                ? data['ad'] as Map<String, dynamic>
                : (data['data'] is Map<String, dynamic>
                    ? data['data'] as Map<String, dynamic>
                    : data);
            if (inner.isNotEmpty) {
              created = {...created, ...inner};
              synced = true;
            }
          } else {
            synced = true;
          }
        }
      } catch (_) {
        // Offline / unauthenticated: keep the campaign locally.
      }
      if (!synced) {
        created['id'] = 'ad_${DateTime.now().millisecondsSinceEpoch}';
        created['synced'] = false;
      }
      campaigns.insert(0, created);
      _saveCachedAds();
      selectedTab.value = 'Active';
      Get.offNamed(AppRoutes.adCampaigns);
    } catch (e) {
      Get.snackbar(
        'Campaign Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCreating.value = false;
    }
  }
}
