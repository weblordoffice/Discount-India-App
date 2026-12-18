// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/app_network_image.dart';
import '../../data/services/product_api_service.dart';

/// Shared GetX controller for Products, Categories, Barcode Lookup, Wishlist & Reviews.
class ProductsController extends GetxController {
  final isLoadingCategories = false.obs;
  final isLoadingProducts = false.obs;
  final isLoadingDetail = false.obs;
  final isLookingUpBarcode = false.obs;
  final isLoadingReviews = false.obs;
  final isSubmittingReview = false.obs;

  final categoriesError = ''.obs;
  final productsError = ''.obs;
  final reviewsError = ''.obs;

  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;

  final categories = <Map<String, dynamic>>[].obs;
  final filterPills = <String>['All'].obs;
  final products = <Map<String, dynamic>>[].obs;
  final reviews = <Map<String, dynamic>>[].obs;

  static const List<({IconData icon, Color color})> _categoryPalette = [
    (icon: Icons.shopping_basket_rounded, color: Color(0xFFEF6C00)),
    (icon: Icons.headphones_rounded, color: Color(0xFF1565C0)),
    (icon: Icons.checkroom_rounded, color: Color(0xFFE30613)),
    (icon: Icons.kitchen_rounded, color: Color(0xFF37474F)),
    (icon: Icons.spa_rounded, color: Color(0xFFD81B60)),
    (icon: Icons.sports_soccer_rounded, color: Color(0xFF2E7D32)),
    (icon: Icons.toys_rounded, color: Color(0xFFFB8C00)),
    (icon: Icons.medical_services_rounded, color: Color(0xFF138808)),
    (icon: Icons.category_rounded, color: Color(0xFF607D8B)),
  ];

  List<Map<String, dynamic>> get filteredProducts {
    final cat = selectedCategory.value;
    final q = searchQuery.value.trim().toLowerCase();
    return products.where((p) {
      final matchesCat =
          cat == 'All' ||
          (p['category']?.toString().toLowerCase() ?? '') == cat.toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          (p['name']?.toString().toLowerCase().contains(q) ?? false);
      return matchesCat && matchesQuery;
    }).toList();
  }

  Future<void> loadCategories() async {
    isLoadingCategories.value = true;
    categoriesError.value = '';
    try {
      if (!Get.isRegistered<ProductApiService>()) return;
      final response = await Get.find<ProductApiService>().getCategories();
      final raw = _extractList(response.data, ['categories', 'data']);
      final mapped = <Map<String, dynamic>>[];
      final pills = <String>['All'];
      for (var i = 0; i < raw.length; i++) {
        final item = raw[i];
        final title = item is String
            ? item
            : (item is Map
                ? (item['name'] ?? item['title'] ?? '').toString()
                : '');
        if (title.isEmpty) continue;
        final style = _categoryPalette[i % _categoryPalette.length];
        final img = item is Map<String, dynamic>
            ? AppNetworkImage.extractUrl(item)
            : '';
        mapped.add({
          'title': title,
          'imageUrl': img,
          'icon': style.icon,
          'color': style.color,
        });
        if (!pills.contains(title)) pills.add(title);
      }
      categories.assignAll(mapped);
      filterPills.assignAll(pills);
    } catch (_) {
      categoriesError.value = 'Unable to load categories';
      categories.clear();
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> loadProducts({String? query, String? category}) async {
    if (query != null) searchQuery.value = query;
    if (category != null) selectedCategory.value = category;

    isLoadingProducts.value = true;
    productsError.value = '';
    try {
      if (!Get.isRegistered<ProductApiService>()) return;
      final response = await Get.find<ProductApiService>().getProducts(
        query: searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
        category: selectedCategory.value == 'All'
            ? null
            : selectedCategory.value,
        limit: 20,
      );
      final raw = _extractMapList(response.data, ['products', 'items', 'data']);
      final colors = [
        const Color(0xFFD84315),
        const Color(0xFFEF6C00),
        const Color(0xFFFBC02D),
        const Color(0xFF2E7D32),
      ];
      products.assignAll(
        List.generate(raw.length, (i) => _normalizeProduct(raw[i], colors[i % colors.length])),
      );
    } catch (_) {
      productsError.value = 'Unable to load products';
      products.clear();
    } finally {
      isLoadingProducts.value = false;
    }
  }

  Future<Map<String, dynamic>?> lookupBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;
    isLookingUpBarcode.value = true;
    try {
      // 1. Check the already-loaded catalog first.
      final cached = _findInLoadedProducts(code);
      if (cached != null) return cached;

      if (!Get.isRegistered<ProductApiService>()) return null;
      final api = Get.find<ProductApiService>();

      // 2. Primary lookup: GET /products/barcode/:barcode
      try {
        final response = await api.getProductByBarcode(barcode: code);
        final payload = _extractProductMap(response.data);
        if (payload != null) {
          return _normalizeProduct(payload, const Color(0xFFE30613));
        }
      } catch (_) {
        // Fall through to catalog search fallback.
      }

      // 3. Fallback: search the catalog by the scanned barcode.
      try {
        final response = await api.getProducts(query: code, limit: 20);
        final raw = _extractMapList(response.data, ['products', 'items', 'data']);
        for (final item in raw) {
          final itemBarcode =
              (item['barcode'] ?? item['sku'] ?? item['ean'] ?? '')
                  .toString()
                  .trim();
          if (itemBarcode == code || itemBarcode.contains(code)) {
            return _normalizeProduct(
              Map<String, dynamic>.from(item),
              const Color(0xFFE30613),
            );
          }
        }
      } catch (_) {
        // Ignore fallback errors and report not found.
      }
    } catch (_) {
      return null;
    } finally {
      isLookingUpBarcode.value = false;
    }
    return null;
  }

  Map<String, dynamic>? _findInLoadedProducts(String barcode) {
    for (final p in products) {
      final raw = p['raw'];
      final candidates = <String>[
        (p['barcode'] ?? '').toString().trim(),
        if (raw is Map)
          (raw['barcode'] ?? raw['sku'] ?? raw['ean'] ?? '')
              .toString()
              .trim(),
      ];
      if (candidates.any((c) => c.isNotEmpty && c == barcode)) {
        return Map<String, dynamic>.from(p);
      }
    }
    return null;
  }

  Map<String, dynamic>? _extractProductMap(dynamic data) {
    if (data is List && data.isNotEmpty) {
      return _extractProductMap(data.first);
    }
    if (data is! Map) return null;
    final map = Map<String, dynamic>.from(data);
    for (final key in ['product', 'data', 'item']) {
      final child = map[key];
      if (child is Map) {
        final nested = _extractProductMap(child);
        if (nested != null) return nested;
      }
    }
    final hasName = (map['name'] ?? map['title'] ?? '').toString().trim()
        .isNotEmpty;
    return hasName ? map : null;
  }

  Future<bool> toggleWishlist(String productId) async {
    if (productId.isEmpty || !Get.isRegistered<ProductApiService>()) {
      return false;
    }
    try {
      await Get.find<ProductApiService>().addToWishlist(productId: productId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadReviews(String productId) async {
    isLoadingReviews.value = true;
    reviewsError.value = '';
    try {
      if (!Get.isRegistered<ProductApiService>()) return;
      final response = await Get.find<ProductApiService>().getReviews(
        productId: productId,
      );
      final raw = _extractMapList(response.data, ['reviews', 'data']);
      reviews.assignAll(
        raw.map((r) {
          final name = (r['userName'] ?? r['author'] ?? 'Customer').toString();
          return {
            'initial': name.isNotEmpty ? name[0].toUpperCase() : 'C',
            'name': name,
            'time': (r['createdAt'] ?? '').toString(),
            'rating': (r['rating'] is num)
                ? (r['rating'] as num).toInt()
                : int.tryParse(r['rating']?.toString() ?? '5') ?? 5,
            'likes': (r['likes'] is num) ? (r['likes'] as num).toInt() : 0,
            'comment': (r['comment'] ?? r['review'] ?? '').toString(),
          };
        }).toList(),
      );
    } catch (_) {
      reviewsError.value = 'Unable to load reviews';
      reviews.clear();
    } finally {
      isLoadingReviews.value = false;
    }
  }

  Future<bool> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final trimmed = comment.trim();
    if (trimmed.isEmpty || !Get.isRegistered<ProductApiService>()) return false;

    isSubmittingReview.value = true;
    try {
      await Get.find<ProductApiService>().submitReview(
        productId: productId,
        rating: rating,
        comment: trimmed,
      );
      await loadReviews(productId);
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmittingReview.value = false;
    }
  }

  Map<String, dynamic> _normalizeProduct(Map<String, dynamic> m, Color color) {
    final price = _toNum(m['price'] ?? m['sellingPrice']);
    final mrp = _toNum(m['mrp'] ?? m['originalPrice']);
    final off = (mrp > 0 && price > 0 && mrp > price)
        ? '${(((mrp - price) / mrp) * 100).round()}% OFF'
        : (m['discount']?.toString() ?? '');
    return {
      'id': (m['_id'] ?? m['id'] ?? '').toString(),
      'name': (m['name'] ?? m['title'] ?? '').toString(),
      'weight': (m['unit'] ?? m['weight'] ?? '').toString(),
      'description': (m['description'] ?? '').toString(),
      'price': price > 0 ? '₹${price.round()}' : '',
      'mrp': mrp > 0 ? '₹${mrp.round()}' : '',
      'off': off,
      'category': (m['category'] ?? '').toString(),
      'barcode': (m['barcode'] ?? m['sku'] ?? m['ean'] ?? '').toString(),
      'imageUrl': AppNetworkImage.extractUrl(m),
      'imageUrls': AppNetworkImage.extractUrls(m),
      'color': color,
      'raw': m,
    };
  }

  List<dynamic> _extractList(dynamic data, List<String> keys) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        if (data[key] is List) return data[key] as List;
      }
      if (data['data'] is Map<String, dynamic>) {
        final inner = data['data'] as Map<String, dynamic>;
        for (final key in keys) {
          if (inner[key] is List) return inner[key] as List;
        }
      }
    }
    return const [];
  }

  List<Map<String, dynamic>> _extractMapList(dynamic data, List<String> keys) {
    return _extractList(data, keys).whereType<Map<String, dynamic>>().toList();
  }

  double _toNum(dynamic val) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '') ?? 0;
  }
}
