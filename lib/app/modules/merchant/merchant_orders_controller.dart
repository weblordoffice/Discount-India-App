import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/bill_api_service.dart';
import 'merchant_dashboard_controller.dart';

/// GetX controller for Merchant Delivery Orders & Store Reservations.
class MerchantOrdersController extends GetxController {
  static const String _reservationsCacheKey = 'merchant_reservations_cache';

  final isLoadingOrders = false.obs;
  final isUpdatingStatus = false.obs;
  final isLoadingReservations = false.obs;
  final ordersError = ''.obs;

  final selectedOrderTab = 'Pending'.obs;
  final selectedReservationTab = 'Pending'.obs;

  final orders = <Map<String, dynamic>>[].obs;
  final reservations = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedReservations();
    loadOrders();
    loadReservations();
  }

  void _loadCachedReservations() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final raw = box.read<dynamic>(_reservationsCacheKey);
      if (raw is List) {
        reservations.assignAll(
          raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (_) {}
  }

  void _saveCachedReservations() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      box.write(_reservationsCacheKey, reservations.toList());
    } catch (_) {}
  }

  String normalizeUiStatus(String raw) {
    final s = raw.trim().toLowerCase();
    if (s == 'dispatched' || s == 'out for delivery' || s == 'out_for_delivery') {
      return 'Out for Delivery';
    }
    if (s == 'delivered' || s == 'completed') {
      return 'Delivered';
    }
    if (s == 'preparing') {
      return 'Preparing';
    }
    return 'Pending';
  }

  String toApiDeliveryStatus(String uiStatus) {
    final s = uiStatus.trim().toLowerCase();
    if (s == 'out for delivery' || s == 'dispatched') {
      return 'dispatched';
    }
    if (s == 'delivered' || s == 'completed') {
      return 'delivered';
    }
    return 'preparing';
  }

  List<Map<String, dynamic>> get filteredOrders {
    final tab = selectedOrderTab.value;
    return orders.where((o) {
      final status = normalizeUiStatus(
        (o['deliveryStatus'] ?? o['status'] ?? 'Pending').toString(),
      );
      if (tab == 'Pending') {
        return status == 'Pending' || status == 'Preparing';
      }
      if (tab == 'Out for Delivery') {
        return status == 'Out for Delivery';
      }
      return status == 'Delivered';
    }).toList();
  }

  int get pendingOrdersCount => orders.where((o) {
    final status = normalizeUiStatus(
      (o['deliveryStatus'] ?? o['status'] ?? 'Pending').toString(),
    );
    return status == 'Pending' || status == 'Preparing';
  }).length;

  Future<void> loadOrders() async {
    isLoadingOrders.value = true;
    ordersError.value = '';
    try {
      List<Map<String, dynamic>> parsed = [];
      if (Get.isRegistered<BillApiService>()) {
        final res = await Get.find<BillApiService>().getBills(limit: 50);
        final data = res.data;
        List<dynamic> rawList = const [];
        if (data is List) {
          rawList = data;
        } else if (data is Map<String, dynamic>) {
          if (data['bills'] is List) {
            rawList = data['bills'] as List;
          } else if (data['orders'] is List) {
            rawList = data['orders'] as List;
          } else if (data['data'] is List) {
            rawList = data['data'] as List;
          } else if (data['data'] is Map && data['data']['bills'] is List) {
            rawList = data['data']['bills'] as List;
          }
        }
        parsed = rawList
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      if (parsed.isEmpty &&
          Get.isRegistered<MerchantDashboardController>()) {
        final dashOrders = Get.find<MerchantDashboardController>().recentOrders;
        if (dashOrders.isNotEmpty) {
          parsed = dashOrders.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      }

      orders.assignAll(parsed);
    } catch (_) {
      ordersError.value = 'Unable to load delivery orders';
    } finally {
      isLoadingOrders.value = false;
    }
  }

  Future<bool> updateDeliveryStatus({
    required String billId,
    required String uiStatus,
  }) async {
    isUpdatingStatus.value = true;
    try {
      final cleanId = billId.replaceAll('#', '').trim();
      final loggedIn = Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn;
      if (loggedIn &&
          Get.isRegistered<BillApiService>() &&
          cleanId.isNotEmpty) {
        try {
          await Get.find<BillApiService>().updateDeliveryStatus(
            billId: cleanId,
            status: toApiDeliveryStatus(uiStatus),
          );
        } catch (_) {
          // Offline / guest mode: keep the status change locally.
        }
      }

      final idx = orders.indexWhere((o) {
        final id = (o['id'] ?? o['_id'] ?? o['billNumber'] ?? o['orderId'] ?? '')
            .toString()
            .replaceAll('#', '');
        return id == cleanId;
      });
      if (idx >= 0) {
        final updated = Map<String, dynamic>.from(orders[idx]);
        updated['deliveryStatus'] = uiStatus;
        updated['status'] = uiStatus;
        orders[idx] = updated;
      }
      return true;
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        'Could not update delivery status on server',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isUpdatingStatus.value = false;
    }
  }

  Future<void> loadReservations() async {
    isLoadingReservations.value = true;
    try {
      if (Get.isRegistered<BillApiService>()) {
        final res = await Get.find<BillApiService>().getBills(
          range: 'reservations',
          limit: 30,
        );
        final data = res.data;
        List<dynamic> rawList = const [];
        if (data is Map<String, dynamic>) {
          if (data['reservations'] is List) {
            rawList = data['reservations'] as List;
          } else if (data['data'] is Map &&
              data['data']['reservations'] is List) {
            rawList = data['data']['reservations'] as List;
          }
        }
        if (rawList.isNotEmpty) {
          reservations.assignAll(
            rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
          );
          _saveCachedReservations();
        }
      }
    } catch (_) {
      // Keep cached reservations
    } finally {
      isLoadingReservations.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredReservations {
    final tab = selectedReservationTab.value;
    return reservations.where((r) {
      final status = (r['status'] ?? 'Pending').toString().toLowerCase();
      if (tab == 'Completed') {
        return status == 'completed' || status == 'delivered';
      }
      return status != 'completed' && status != 'delivered';
    }).toList();
  }

  Future<void> updateReservationStatus(int index, String newStatus) async {
    final list = filteredReservations;
    if (index < 0 || index >= list.length) return;
    final target = list[index];
    final realIdx = reservations.indexOf(target);
    if (realIdx < 0) return;

    final updated = Map<String, dynamic>.from(target);
    updated['status'] = newStatus;
    reservations[realIdx] = updated;
    _saveCachedReservations();

    final billId = (updated['id'] ?? updated['_id'] ?? '').toString();
    if (billId.isNotEmpty && Get.isRegistered<BillApiService>()) {
      try {
        await Get.find<BillApiService>().updateDeliveryStatus(
          billId: billId,
          status: toApiDeliveryStatus(newStatus),
        );
      } catch (_) {}
    }
  }
}
