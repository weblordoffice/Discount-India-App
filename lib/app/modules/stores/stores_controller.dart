import 'package:get/get.dart';

import '../../core/services/location_service.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/services/store_api_service.dart';
import 'nearby_stores_view.dart';

/// Controller for Nearby Stores discovery and Store QR fetching.
class StoresController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final selectedRadiusKm = 10.0.obs;
  final stores = <StoreModel>[].obs;

  final isLoadingQr = false.obs;
  final qrPayload = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadNearbyStores();
  }

  List<StoreModel> get filteredStores {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return stores;
    return stores
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.address.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> loadNearbyStores({double? radiusKm}) async {
    if (radiusKm != null) {
      selectedRadiusKm.value = radiusKm;
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      double lat = 12.9716;
      double lng = 77.5946;
      if (Get.isRegistered<LocationService>()) {
        final loc = Get.find<LocationService>();
        lat = loc.latitude.value;
        lng = loc.longitude.value;
      }
      if (!Get.isRegistered<StoreApiService>()) return;

      final response = await Get.find<StoreApiService>().getNearbyStores(
        longitude: lng,
        latitude: lat,
        radiusKm: selectedRadiusKm.value,
      );
      stores.assignAll(_extractStores(response.data));
    } catch (_) {
      errorMessage.value = 'Unable to load nearby stores';
      stores.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStoreQr(String storeId) async {
    isLoadingQr.value = true;
    try {
      if (!Get.isRegistered<StoreApiService>()) return;
      final response = await Get.find<StoreApiService>().getStoreQr(
        storeId: storeId,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        qrPayload.value =
            (payload['qrCode'] ??
                    payload['qrData'] ??
                    payload['code'] ??
                    storeId)
                .toString();
      }
    } catch (_) {
      qrPayload.value = storeId;
    } finally {
      isLoadingQr.value = false;
    }
  }

  List<StoreModel> _extractStores(dynamic data) {
    List<dynamic> rawList = const [];
    if (data is List) {
      rawList = data;
    } else if (data is Map<String, dynamic>) {
      if (data['stores'] is List) {
        rawList = data['stores'] as List;
      } else if (data['data'] is List) {
        rawList = data['data'] as List;
      } else if (data['data'] is Map && data['data']['stores'] is List) {
        rawList = data['data']['stores'] as List;
      }
    }

    return rawList.whereType<Map<String, dynamic>>().map((m) {
      final ratingRaw = m['rating'] ?? m['averageRating'] ?? 0;
      final rating = ratingRaw is num
          ? ratingRaw.toDouble()
          : double.tryParse(ratingRaw.toString()) ?? 0.0;
      final distRaw = m['distanceKm'] ?? m['distance'];
      final distance = distRaw != null ? '$distRaw km' : '';
      return StoreModel(
        id: (m['_id'] ?? m['id'] ?? '').toString(),
        name: (m['name'] ?? m['storeName'] ?? 'Store').toString(),
        distance: distance,
        rating: rating,
        reviews: m['reviewCount'] != null || m['reviewsCount'] != null
            ? '${m['reviewCount'] ?? m['reviewsCount']} reviews'
            : '',
        discount: (m['discountLabel'] ?? m['cashbackRate'] ?? '').toString(),
        address: (m['address'] ?? '').toString(),
        hours: (m['timings'] ?? m['hours'] ?? '').toString(),
        imageUrl: AppNetworkImage.extractUrl(m),
      );
    }).toList();
  }
}
