import 'package:get/get.dart';

import '../../core/services/location_service.dart';
import '../../data/services/shopping_list_api_service.dart';

/// Controller for Shopping Lists, 3-Store Basket Comparison, and Store Reservation.
class ShoppingListController extends GetxController {
  final isSaving = false.obs;
  final isComparing = false.obs;
  final isReserving = false.obs;

  final listId = ''.obs;
  final listTitle = 'My Shopping List'.obs;
  final savingsText = ''.obs;

  final checklist = <Map<String, dynamic>>[].obs;
  final comparedStores = <Map<String, dynamic>>[].obs;
  final reservationStores = <Map<String, String>>[].obs;

  void addItem(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    checklist.add({'name': trimmed, 'checked': false});
  }

  void toggleItem(int index, bool value) {
    final updated = Map<String, dynamic>.from(checklist[index]);
    updated['checked'] = value;
    checklist[index] = updated;
  }

  Future<bool> saveShoppingList(String title) async {
    listTitle.value = title.trim().isEmpty ? 'My Shopping List' : title.trim();
    isSaving.value = true;
    try {
      if (Get.isRegistered<ShoppingListApiService>()) {
        final items =
            checklist.map((e) => {'name': e['name'], 'qty': 1}).toList();
        final response = await Get.find<ShoppingListApiService>()
            .createShoppingList(title: listTitle.value, items: items);
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final id = data['_id'] ??
              data['id'] ??
              (data['data'] is Map ? data['data']['_id'] : null);
          if (id != null) listId.value = id.toString();
        }
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> compareThreeStores() async {
    isComparing.value = true;
    try {
      if (!Get.isRegistered<ShoppingListApiService>()) return;
      final loc = Get.isRegistered<LocationService>()
          ? Get.find<LocationService>()
          : null;
      final items =
          checklist.map((e) => {'name': e['name'], 'qty': 1}).toList();
      final response = await Get.find<ShoppingListApiService>().compareAdhoc(
        items: items,
        latitude: loc?.latitude.value ?? 12.9716,
        longitude: loc?.longitude.value ?? 77.5946,
      );
      final data = response.data;
      if (data is Map<String, dynamic> && data['stores'] is List) {
        final rawStores = (data['stores'] as List)
            .whereType<Map<String, dynamic>>()
            .toList();
        comparedStores.assignAll(
          List.generate(rawStores.length, (i) {
            final s = rawStores[i];
            return {
              'id': (s['storeId'] ?? s['_id'] ?? 'store_$i').toString(),
              'name': (s['storeName'] ?? s['name'] ?? 'Store').toString(),
              'price': '₹${s['totalPrice'] ?? s['price'] ?? 0}',
              'isBest': i == 0,
            };
          }),
        );
        reservationStores.assignAll(
          rawStores.map((s) {
            return {
              'id': (s['storeId'] ?? s['_id'] ?? '').toString(),
              'name': (s['storeName'] ?? s['name'] ?? 'Store').toString(),
              'distance': s['distanceKm'] != null
                  ? '${s['distanceKm']} km'
                  : '',
            };
          }).toList(),
        );
      }
    } catch (_) {
      comparedStores.clear();
    } finally {
      isComparing.value = false;
    }
  }

  Future<bool> reserveAtStore(String storeId) async {
    isReserving.value = true;
    try {
      if (Get.isRegistered<ShoppingListApiService>()) {
        await Get.find<ShoppingListApiService>().reserveShoppingList(
          listId: listId.value,
          storeId: storeId,
        );
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isReserving.value = false;
    }
  }
}
