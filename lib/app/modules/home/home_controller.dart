// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/location_service.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/services/ads_api_service.dart';
import '../../data/services/banner_api_service.dart';
import '../../data/services/product_api_service.dart';
import '../../routes/app_routes.dart';

/// Controller for Customer Home: GPS delivery location, active ad banner, and popular deals.
class HomeController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final promoTitle = ''.obs;
  final promoSubtitle = ''.obs;
  final promoImageUrl = ''.obs;
  final activeAdId = ''.obs;
  final homeBanners = <Map<String, dynamic>>[].obs;
  final popularDeals = <Map<String, dynamic>>[].obs;

  LocationService get locationService => Get.isRegistered<LocationService>()
      ? Get.find<LocationService>()
      : Get.put(LocationService(), permanent: true);

  @override
  void onInit() {
    super.onInit();
    _initLocationAndLoad();
  }

  Future<void> _initLocationAndLoad() async {
    await locationService.detectCurrentLocation(
      requestPermissionIfDenied: true,
    );
    await loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await Future.wait([
        _fetchPopularProducts(),
        _fetchHomeBanners(),
        _fetchActivePromo(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchHomeBanners() async {
    if (!Get.isRegistered<BannerApiService>()) return;
    try {
      final response = await Get.find<BannerApiService>().getBanners();
      final list = _extractList(response.data, ['banners', 'data']);
      homeBanners.assignAll(
        list.map((b) {
          return {
            'id': (b['_id'] ?? b['id'] ?? '').toString(),
            'title': (b['title'] ?? '').toString().trim(),
            'subtitle': (b['subtitle'] ?? '').toString().trim(),
            'imageUrl': AppNetworkImage.extractUrl(b),
            'badgeText': (b['badgeText'] ?? '').toString().trim(),
            'actionType': (b['actionType'] ?? 'none').toString().trim(),
            'actionValue': (b['actionValue'] ?? '').toString().trim(),
          };
        }).toList(),
      );
    } catch (_) {
      homeBanners.clear();
    }
  }

  Future<void> onBannerTap(Map<String, dynamic> banner) async {
    final id = (banner['id'] ?? '').toString();
    if (id.isNotEmpty && Get.isRegistered<BannerApiService>()) {
      try {
        await Get.find<BannerApiService>().trackBannerClick(bannerId: id);
      } catch (_) {}
    }
    final actionType = (banner['actionType'] ?? 'none').toString().toLowerCase();
    final actionValue = (banner['actionValue'] ?? '').toString().trim();

    switch (actionType) {
      case 'external_url':
        if (actionValue.isNotEmpty) {
          final uri = Uri.tryParse(actionValue);
          if (uri != null) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
        break;
      case 'in_app':
        if (actionValue.isNotEmpty) {
          Get.toNamed(actionValue);
        }
        break;
      case 'store':
        Get.toNamed(
          AppRoutes.stores,
          arguments: actionValue.isNotEmpty ? {'storeId': actionValue} : null,
        );
        break;
      case 'category':
        Get.toNamed(
          AppRoutes.products,
          arguments: actionValue.isNotEmpty ? {'category': actionValue} : null,
        );
        break;
      case 'affiliate':
        Get.toNamed(AppRoutes.affiliate);
        break;
      default:
        break;
    }
  }

  Future<void> trackPromoClick() async {
    if (activeAdId.value.isEmpty || !Get.isRegistered<AdsApiService>()) return;
    try {
      await Get.find<AdsApiService>().trackAdClick(adId: activeAdId.value);
    } catch (_) {}
  }

  Future<void> _fetchPopularProducts() async {
    if (!Get.isRegistered<ProductApiService>()) return;
    try {
      final response = await Get.find<ProductApiService>().getProducts(
        limit: 6,
      );
      final parsed = _extractList(response.data, ['products', 'items', 'data']);
      final palette = [
        (Icons.breakfast_dining_rounded, const Color(0xFFFFB300)),
        (Icons.shopping_bag_rounded, const Color(0xFFD84315)),
        (Icons.local_drink_rounded, const Color(0xFFF57C00)),
        (Icons.local_grocery_store_rounded, const Color(0xFF138808)),
      ];
      popularDeals.assignAll(
        List.generate(parsed.length, (i) {
          final raw = parsed[i];
          final style = palette[i % palette.length];
          final priceNum = _toNum(raw['price'] ?? raw['sellingPrice']);
          final mrpNum = _toNum(raw['mrp'] ?? raw['originalPrice']);
          final offPct = (mrpNum > 0 && priceNum > 0 && mrpNum > priceNum)
              ? '${(((mrpNum - priceNum) / mrpNum) * 100).round()}% OFF'
              : (raw['discount']?.toString() ?? '');
          return {
            'id': (raw['_id'] ?? raw['id'] ?? '').toString(),
            'name': (raw['name'] ?? raw['title'] ?? '').toString(),
            'weight': (raw['unit'] ?? raw['weight'] ?? '').toString(),
            'description': (raw['description'] ?? '').toString(),
            'category': (raw['category'] ?? '').toString(),
            'price': priceNum > 0 ? '₹${priceNum.round()}' : '',
            'mrp': mrpNum > 0 ? '₹${mrpNum.round()}' : '',
            'off': offPct,
            'imageUrl': AppNetworkImage.extractUrl(raw),
            'imageUrls': AppNetworkImage.extractUrls(raw),
            'icon': style.$1,
            'color': style.$2,
            'raw': raw,
          };
        }),
      );
    } catch (e) {
      errorMessage.value = 'Unable to load deals right now';
      popularDeals.clear();
    }
  }

  Future<void> _fetchActivePromo() async {
    if (!Get.isRegistered<AdsApiService>()) return;
    try {
      final response = await Get.find<AdsApiService>().getActiveAds(
        latitude: locationService.latitude.value,
        longitude: locationService.longitude.value,
      );
      final ads = _extractList(response.data, ['ads', 'data']);
      if (ads.isNotEmpty) {
        final first = ads.first;
        activeAdId.value = (first['_id'] ?? first['id'] ?? '').toString();
        promoTitle.value = first['title']?.toString().trim() ?? '';
        promoSubtitle.value =
            (first['description'] ?? first['offer'] ?? '').toString().trim();
        promoImageUrl.value = AppNetworkImage.extractUrl(first);
      } else {
        activeAdId.value = '';
        promoTitle.value = '';
        promoSubtitle.value = '';
        promoImageUrl.value = '';
      }
    } catch (_) {
      activeAdId.value = '';
      promoTitle.value = '';
      promoSubtitle.value = '';
      promoImageUrl.value = '';
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic data, List<String> keys) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final candidate = data[key];
        if (candidate is List) {
          return candidate.whereType<Map<String, dynamic>>().toList();
        }
        if (candidate is Map<String, dynamic>) {
          for (final nestedKey in keys) {
            final nested = candidate[nestedKey];
            if (nested is List) {
              return nested.whereType<Map<String, dynamic>>().toList();
            }
          }
        }
      }
    }
    return const [];
  }

  double _toNum(dynamic val) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '') ?? 0;
  }
}
