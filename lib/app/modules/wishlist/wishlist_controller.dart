// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/app_network_image.dart';
import '../../data/services/product_api_service.dart';

class WishlistController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final items = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    if (!Get.isRegistered<ProductApiService>()) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<ProductApiService>().getWishlist();
      final list = _extractList(res.data);
      items.assignAll(list.map(_normalizeItem));
    } catch (_) {
      errorMessage.value = 'Unable to load wishlist';
      items.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void removeAt(int index) {
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
  }

  void clearWishlist() {
    items.clear();
  }

  Future<void> addProductToWishlist(String productId) async {
    if (!Get.isRegistered<ProductApiService>()) return;
    try {
      await Get.find<ProductApiService>().addToWishlist(productId: productId);
      await loadWishlist();
    } catch (_) {}
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        final inner = data['items'] ?? data['wishlist'] ?? data['products'];
        if (inner is List) return inner;
      }
      final direct = raw['items'] ?? raw['wishlist'] ?? raw['products'];
      if (direct is List) return direct;
    }
    return const [];
  }

  Map<String, dynamic> _normalizeItem(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final product = map['product'] is Map<String, dynamic>
        ? map['product'] as Map<String, dynamic>
        : map;
    final name = (product['name'] ?? product['title'] ?? 'Product').toString();
    final priceVal =
        product['price'] ?? product['sellingPrice'] ?? product['mrp'] ?? '0';
    final priceStr = priceVal.toString().startsWith('₹')
        ? priceVal.toString()
        : '₹$priceVal';

    return {
      'id': (product['_id'] ?? product['id'] ?? map['_id'] ?? '').toString(),
      'name': name,
      'price': priceStr,
      'mrp': product['mrp'] != null ? '₹${product['mrp']}' : '',
      'off': (product['discount'] ?? '').toString(),
      'weight': (product['unit'] ?? product['weight'] ?? '').toString(),
      'description': (product['description'] ?? '').toString(),
      'imageUrl': AppNetworkImage.extractUrl(product),
      'imageUrls': AppNetworkImage.extractUrls(product),
      'icon': Icons.shopping_bag_rounded,
      'color': const Color(0xFF3F51B5),
      'raw': product,
    };
  }
}
