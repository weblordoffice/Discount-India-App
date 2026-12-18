// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/location_service.dart';
import '../../core/widgets/app_network_image.dart';
import '../../data/services/compare_api_service.dart';

/// Controller for Price Comparison & AI Shopping Assistant powered by CompareApiService.
class CompareController extends GetxController {
  final isLoading = false.obs;
  final isAskingAi = false.obs;
  final errorMessage = ''.obs;

  final bestStoreSummary = ''.obs;
  final stores = <Map<String, dynamic>>[].obs;
  final messages = <Map<String, dynamic>>[].obs;

  Future<void> compareProduct({String? productId, String? query}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      if (!Get.isRegistered<CompareApiService>()) return;
      final loc = Get.isRegistered<LocationService>()
          ? Get.find<LocationService>()
          : null;
      final response = await Get.find<CompareApiService>().compareProduct(
        productId: productId,
        query: query,
        latitude: loc?.latitude.value,
        longitude: loc?.longitude.value,
      );
      final parsed = _extractComparison(response.data);
      stores.assignAll(parsed);
      if (parsed.isNotEmpty) {
        final best = parsed.first;
        bestStoreSummary.value = '${best['price']} at ${best['name']}';
      } else {
        bestStoreSummary.value = '';
      }
    } catch (_) {
      errorMessage.value = 'Unable to compare prices right now';
      stores.clear();
      bestStoreSummary.value = '';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> askAssistant(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;
    messages.add({'text': trimmed, 'isUser': true});
    isAskingAi.value = true;
    try {
      String reply = '';
      if (Get.isRegistered<CompareApiService>()) {
        final compareService = Get.find<CompareApiService>();
        final loc = Get.isRegistered<LocationService>()
            ? Get.find<LocationService>()
            : null;
        try {
          final aiResponse = await compareService.aiAssistant(
            query: trimmed,
            latitude: loc?.latitude.value,
            longitude: loc?.longitude.value,
          );
          final data = aiResponse.data;
          if (data is Map<String, dynamic>) {
            reply = (data['recommendation'] ??
                    data['reply'] ??
                    data['answer'] ??
                    data['message'] ??
                    (data['data'] is Map
                        ? (data['data']['recommendation'] ??
                            data['data']['reply'] ??
                            data['data']['message'])
                        : null) ??
                    '')
                .toString()
                .trim();
          }
        } catch (_) {
          // Fallback to product comparison if AI assistant endpoint is unavailable
        }

        if (reply.isEmpty) {
          final response = await compareService.compareProduct(
            query: trimmed,
            latitude: loc?.latitude.value,
            longitude: loc?.longitude.value,
          );
          final parsed = _extractComparison(response.data);
          if (parsed.isNotEmpty) {
            final best = parsed.first;
            reply =
                'Best match: ${best['name']} at ${best['price']}. Compare ${parsed.length} stores available.';
          }
        }
      }
      if (reply.isNotEmpty) {
        messages.add({'text': reply, 'isUser': false});
      } else {
        messages.add({
          'text': 'No comparison deals found for "$trimmed".',
          'isUser': false,
        });
      }
    } catch (_) {
      messages.add({
        'text': 'Unable to reach AI assistant right now. Please try again.',
        'isUser': false,
      });
    } finally {
      isAskingAi.value = false;
    }
  }

  List<Map<String, dynamic>> _extractComparison(dynamic data) {
    List<dynamic> rawList = const [];
    if (data is List) {
      rawList = data;
    } else if (data is Map<String, dynamic>) {
      if (data['stores'] is List) {
        rawList = data['stores'] as List;
      } else if (data['comparisons'] is List) {
        rawList = data['comparisons'] as List;
      } else if (data['data'] is List) {
        rawList = data['data'] as List;
      } else if (data['data'] is Map && data['data']['stores'] is List) {
        rawList = data['data']['stores'] as List;
      }
    }

    final palette = [
      const Color(0xFFE30613),
      const Color(0xFF689F38),
      const Color(0xFF111111),
      const Color(0xFF1565C0),
    ];

    final list = rawList.whereType<Map<String, dynamic>>().toList();
    return List.generate(list.length, (i) {
      final m = list[i];
      final name = (m['storeName'] ?? m['name'] ?? 'Store').toString();
      final priceVal = m['price'] ?? m['sellingPrice'] ?? 0;
      return {
        'name': name,
        'price': '₹$priceVal',
        'badge': i == 0 ? 'Best' : null,
        'tag': name.isNotEmpty ? name[0].toUpperCase() : 'S',
        'imageUrl': AppNetworkImage.extractUrl(m),
        'color': palette[i % palette.length],
      };
    });
  }
}
