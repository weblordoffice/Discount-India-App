import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../data/services/product_api_service.dart';

/// GetX controller for Merchant Inventory & Barcode Price Management.
class MerchantInventoryController extends GetxController {
  static const String _overridesKey = 'merchant_inventory_overrides';

  final isLoading = false.obs;
  final isLookingUpBarcode = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;

  final selectedCategory = 'All'.obs;
  final searchQuery = ''.obs;
  final categories = <String>['All'].obs;
  final products = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadProducts();
  }

  Map<String, dynamic> _readOverrides() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final raw = box.read<dynamic>(_overridesKey);
      if (raw is Map) return Map<String, dynamic>.from(raw);
    } catch (_) {}
    return {};
  }

  void _saveOverride(String key, Map<String, dynamic> data) {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final map = _readOverrides();
      map[key] = data;
      box.write(_overridesKey, map);
    } catch (_) {}
  }

  Future<void> loadCategories() async {
    if (!Get.isRegistered<ProductApiService>()) return;
    try {
      final res = await Get.find<ProductApiService>().getCategories();
      final data = res.data;
      List<dynamic> rawList = const [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['categories'] is List) {
          rawList = data['categories'] as List;
        } else if (data['data'] is List) {
          rawList = data['data'] as List;
        }
      }
      final parsed = rawList
          .map((e) {
            if (e is Map) {
              return (e['name'] ?? e['title'] ?? e['category'] ?? '')
                  .toString()
                  .trim();
            }
            return e.toString().trim();
          })
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
      if (parsed.isNotEmpty) {
        categories.assignAll(['All', ...parsed]);
      }
    } catch (_) {}
  }

  Future<void> loadProducts() async {
    if (!Get.isRegistered<ProductApiService>()) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<ProductApiService>().getProducts(
        query: searchQuery.value.trim().isEmpty
            ? null
            : searchQuery.value.trim(),
        category: selectedCategory.value == 'All'
            ? null
            : selectedCategory.value,
        limit: 50,
      );
      final data = res.data;
      List<dynamic> rawList = const [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['products'] is List) {
          rawList = data['products'] as List;
        } else if (data['data'] is List) {
          rawList = data['data'] as List;
        } else if (data['data'] is Map && data['data']['products'] is List) {
          rawList = data['data']['products'] as List;
        }
      }
      final overrides = _readOverrides();
      final list = rawList.whereType<Map>().map((raw) {
        final item = Map<String, dynamic>.from(raw);
        final id = (item['id'] ?? item['_id'] ?? item['name'] ?? '').toString();
        final override = overrides[id];
        if (override is Map) {
          if (override['price'] != null) item['price'] = override['price'];
          if (override['stock'] != null) item['stock'] = override['stock'];
        }
        return item;
      }).toList();
      products.assignAll(list);
    } catch (_) {
      errorMessage.value = 'Unable to load inventory products';
    } finally {
      isLoading.value = false;
    }
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    loadProducts();
  }

  void setSearchQuery(String q) {
    searchQuery.value = q;
    loadProducts();
  }

  Future<Map<String, dynamic>?> lookupBarcode(String barcode) async {
    final code = barcode.trim();
    if (!Get.isRegistered<ProductApiService>() || code.isEmpty) {
      return null;
    }
    isLookingUpBarcode.value = true;
    try {
      // 1. Check products already loaded in the inventory list.
      for (final p in products) {
        final itemBarcode =
            (p['barcode'] ?? p['sku'] ?? p['ean'] ?? '').toString().trim();
        if (itemBarcode.isNotEmpty && itemBarcode == code) {
          return Map<String, dynamic>.from(p);
        }
      }

      final api = Get.find<ProductApiService>();

      // 2. Primary lookup via barcode endpoint.
      try {
        final res = await api.getProductByBarcode(barcode: code);
        final p = _extractProductMap(res.data);
        if (p != null) return p;
      } catch (_) {}

      // 3. Fallback: catalog search by barcode value.
      try {
        final res = await api.getProducts(query: code, limit: 20);
        final data = res.data;
        List<dynamic> rawList = const [];
        if (data is List) {
          rawList = data;
        } else if (data is Map<String, dynamic>) {
          if (data['products'] is List) {
            rawList = data['products'] as List;
          } else if (data['data'] is List) {
            rawList = data['data'] as List;
          } else if (data['data'] is Map && data['data']['products'] is List) {
            rawList = data['data']['products'] as List;
          }
        }
        for (final item in rawList.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          final itemBarcode =
              (map['barcode'] ?? map['sku'] ?? map['ean'] ?? '')
                  .toString()
                  .trim();
          if (itemBarcode == code || itemBarcode.contains(code)) {
            return map;
          }
        }
      } catch (_) {}
    } finally {
      isLookingUpBarcode.value = false;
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
    final hasName =
        (map['name'] ?? map['title'] ?? '').toString().trim().isNotEmpty;
    return hasName ? map : null;
  }

  Future<void> updateProductPrice({
    String? productId,
    required String productName,
    required int newPrice,
    int? newStock,
  }) async {
    isSaving.value = true;
    try {
      final key = (productId != null && productId.isNotEmpty)
          ? productId
          : productName;
      final existingIdx = products.indexWhere((e) {
        final id = (e['id'] ?? e['_id'] ?? '').toString();
        final name = (e['name'] ?? e['title'] ?? '').toString();
        return (productId != null && productId.isNotEmpty && id == productId) ||
            name.toLowerCase() == productName.toLowerCase();
      });
      int? stockToSave = newStock;
      if (existingIdx >= 0) {
        final updated = Map<String, dynamic>.from(products[existingIdx]);
        updated['price'] = newPrice;
        if (newStock != null) {
          updated['stock'] = newStock;
        } else {
          stockToSave = (updated['stock'] as num?)?.toInt();
        }
        products[existingIdx] = updated;
      }
      _saveOverride(key, {
        'price': newPrice,
        'stock': ?stockToSave,
      });
    } finally {
      isSaving.value = false;
    }
  }
}
