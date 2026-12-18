// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/app_network_image.dart';
import '../../data/services/affiliate_api_service.dart';

class AffiliateController extends GetxController {
  final isLoadingDeals = false.obs;
  final isLoadingFestivals = false.obs;
  final dealsError = ''.obs;
  final festivalsError = ''.obs;
  final partners = <Map<String, dynamic>>[].obs;
  final festivals = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadDeals();
    loadFestivals();
  }

  Future<void> loadDeals({String? category, String? platform}) async {
    if (!Get.isRegistered<AffiliateApiService>()) return;
    isLoadingDeals.value = true;
    dealsError.value = '';
    try {
      final res = await Get.find<AffiliateApiService>().getAffiliateDeals(
        category: category,
        platform: platform,
      );
      final list = _extractList(res.data, const ['deals', 'items', 'offers']);
      partners.assignAll(list.map(_normalizeDeal));
    } catch (_) {
      dealsError.value = 'Unable to load affiliate deals';
      partners.clear();
    } finally {
      isLoadingDeals.value = false;
    }
  }

  Future<void> loadFestivals() async {
    if (!Get.isRegistered<AffiliateApiService>()) return;
    isLoadingFestivals.value = true;
    festivalsError.value = '';
    try {
      final res = await Get.find<AffiliateApiService>().getFestivals();
      final list =
          _extractList(res.data, const ['festivals', 'offers', 'items']);
      festivals.assignAll(list.map(_normalizeFestival));
    } catch (_) {
      festivalsError.value = 'Unable to load festival offers';
      festivals.clear();
    } finally {
      isLoadingFestivals.value = false;
    }
  }

  List<dynamic> _extractList(dynamic raw, List<String> keys) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        for (final k in keys) {
          if (data[k] is List) return data[k] as List;
        }
      }
      for (final k in keys) {
        if (raw[k] is List) return raw[k] as List;
      }
    }
    return const [];
  }

  Map<String, dynamic> _normalizeDeal(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final name =
        (map['platform'] ?? map['name'] ?? map['brand'] ?? 'Partner').toString();
    final cashback = map['cashbackPercent'] ?? map['earnPercent'] ?? 5;
    return {
      'name': name,
      'offer': (map['title'] ?? map['offer'] ?? 'Special Offer').toString(),
      'sub': (map['category'] ?? map['sub'] ?? '').toString(),
      'valid': (map['validTill'] ?? map['valid'] ?? '').toString(),
      'earn': (map['earn'] ?? 'Earn $cashback%').toString(),
      'badge': name.isNotEmpty ? name[0].toUpperCase() : 'D',
      'imageUrl': AppNetworkImage.extractUrl(map),
      'color': const Color(0xFFFFC107),
    };
  }

  Map<String, dynamic> _normalizeFestival(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final off = (map['discount'] ?? map['off'] ?? '').toString();
    return {
      'title': (map['title'] ?? map['name'] ?? 'Festival Offer').toString(),
      'sub': (map['description'] ?? map['sub'] ?? '').toString(),
      'valid': (map['validTill'] ?? map['valid'] ?? '').toString(),
      'off': off.isEmpty ? 'OFFER' : (off.contains('%') ? off : '$off%'),
      'imageUrl': AppNetworkImage.extractUrl(map),
      'icon': Icons.celebration_rounded,
      'color': const Color(0xFFD84315),
    };
  }
}
