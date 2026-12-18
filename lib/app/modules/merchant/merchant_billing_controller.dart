import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/bill_api_service.dart';
import '../../data/services/product_api_service.dart';
import '../../routes/app_routes.dart';
import 'merchant_dashboard_controller.dart';

/// GetX controller for Merchant Offline Billing, Customer QR, and Bill History.
class MerchantBillingController extends GetxController {
  static const String _billsCacheKey = 'merchant_bills_cache';

  // Create Bill state
  final customerPhone = ''.obs;
  final customerName = ''.obs;
  final customerQrCode = ''.obs;
  final paymentMethod = 'Cash'.obs;
  final discountAmount = 0.0.obs;
  final items = <Map<String, dynamic>>[].obs;
  final isSubmitting = false.obs;
  final createError = ''.obs;

  // Product picker state
  final isSearchingProducts = false.obs;
  final catalogProducts = <Map<String, dynamic>>[].obs;

  // Bill history state
  final isLoadingHistory = false.obs;
  final historyError = ''.obs;
  final selectedRange = 'All'.obs;
  final searchQuery = ''.obs;
  final bills = <Map<String, dynamic>>[].obs;

  double get subtotal => items.fold<double>(0.0, (sum, item) {
    final price = (item['price'] as num?)?.toDouble() ?? 0.0;
    final qty = (item['qty'] as num?)?.toInt() ?? 1;
    return sum + (price * qty);
  });

  double get totalAmount {
    final total = subtotal - discountAmount.value;
    return total < 0 ? 0.0 : total;
  }

  @override
  void onInit() {
    super.onInit();
    _loadCachedBills();
    loadBills();
  }

  void _loadCachedBills() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      final cached = box.read<dynamic>(_billsCacheKey);
      if (cached is List) {
        bills.assignAll(
          cached.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (_) {}
  }

  void _saveCachedBills() {
    try {
      final box = GetStorage(StorageKeys.boxName);
      box.write(_billsCacheKey, bills.take(50).toList());
    } catch (_) {}
  }

  void applyScannedCustomer(String rawQr) {
    final trimmed = rawQr.trim();
    if (trimmed.isEmpty) return;
    customerQrCode.value = trimmed;

    // 1. JSON payload ({"phone": "...", "name": "..."})
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        final source = decoded['customer'] is Map
            ? Map<String, dynamic>.from(decoded['customer'] as Map)
            : decoded;
        final phone = (source['phone'] ??
                source['mobile'] ??
                source['customerPhone'] ??
                '')
            .toString()
            .trim();
        final name = (source['name'] ?? source['customerName'] ?? '')
            .toString()
            .trim();
        if (phone.isNotEmpty) customerPhone.value = _last10Digits(phone);
        if (name.isNotEmpty) customerName.value = name;
        return;
      }
    } catch (_) {}

    // 2. Deep link / URL payload (?phone=...&name=...)
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.queryParameters.isNotEmpty) {
      final qp = uri.queryParameters;
      final phone = (qp['phone'] ?? qp['mobile'] ?? qp['customerPhone'] ?? '')
          .trim();
      final name = (qp['name'] ?? qp['customerName'] ?? '').trim();
      if (phone.isNotEmpty || name.isNotEmpty) {
        if (phone.isNotEmpty) customerPhone.value = _last10Digits(phone);
        if (name.isNotEmpty) customerName.value = name;
        return;
      }
    }

    // 3. Plain mobile number or text value
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 10) {
      customerPhone.value = digits.substring(digits.length - 10);
      customerName.value = '';
    } else {
      customerName.value = trimmed;
    }
  }

  String _last10Digits(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 10) return digits.substring(digits.length - 10);
    return digits.isEmpty ? value : digits;
  }

  void addProductItem({
    String? productId,
    required String name,
    required double price,
    int qty = 1,
  }) {
    final idx = items.indexWhere(
      (e) =>
          (productId != null && e['productId'] == productId) ||
          (e['name']?.toString().toLowerCase() == name.toLowerCase()),
    );
    if (idx >= 0) {
      final current = Map<String, dynamic>.from(items[idx]);
      current['qty'] = ((current['qty'] as num?)?.toInt() ?? 1) + qty;
      items[idx] = current;
    } else {
      items.add({
        'productId': ?productId,
        'name': name,
        'price': price,
        'qty': qty,
      });
    }
  }

  void incrementQty(int index) {
    if (index < 0 || index >= items.length) return;
    final current = Map<String, dynamic>.from(items[index]);
    current['qty'] = ((current['qty'] as num?)?.toInt() ?? 1) + 1;
    items[index] = current;
  }

  void decrementQty(int index) {
    if (index < 0 || index >= items.length) return;
    final current = Map<String, dynamic>.from(items[index]);
    final q = (current['qty'] as num?)?.toInt() ?? 1;
    if (q > 1) {
      current['qty'] = q - 1;
      items[index] = current;
    }
  }

  void removeItem(int index) {
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
  }

  void resetBillDraft() {
    customerPhone.value = '';
    customerName.value = '';
    customerQrCode.value = '';
    discountAmount.value = 0.0;
    items.clear();
    createError.value = '';
  }

  Future<void> searchCatalogProducts([String query = '']) async {
    if (!Get.isRegistered<ProductApiService>()) return;
    isSearchingProducts.value = true;
    try {
      final res = await Get.find<ProductApiService>().getProducts(
        query: query.trim().isEmpty ? null : query.trim(),
        limit: 20,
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
      catalogProducts.assignAll(
        rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
      );
    } catch (_) {
      // Keep existing list on transient error
    } finally {
      isSearchingProducts.value = false;
    }
  }

  Future<void> createBill() async {
    if (items.isEmpty || totalAmount <= 0 || isSubmitting.value) return;
    isSubmitting.value = true;
    createError.value = '';

    final dash = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());
    if (dash.storeId.value.isEmpty) {
      await dash.loadAnalytics();
    }
    final storeId = dash.storeId.value.trim();

    final payload = <String, dynamic>{
      'storeId': storeId,
      if (customerPhone.value.trim().isNotEmpty)
        'customerPhone': customerPhone.value.trim(),
      if (customerName.value.trim().isNotEmpty)
        'customerName': customerName.value.trim(),
      if (customerQrCode.value.trim().isNotEmpty)
        'customerQr': customerQrCode.value.trim(),
      'paymentMethod': paymentMethod.value.toLowerCase(),
      'subTotal': subtotal,
      'discountAmount': discountAmount.value,
      'totalAmount': totalAmount,
      'items': items
          .map(
            (e) => {
              if (e['productId'] != null) 'productId': e['productId'],
              'name': e['name'],
              'price': e['price'],
              'quantity': e['qty'],
            },
          )
          .toList(),
    };

    Map<String, dynamic> billMap = {};
    var createdOnServer = false;
    final loggedIn = Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn;
    try {
      if (loggedIn &&
          storeId.isNotEmpty &&
          Get.isRegistered<BillApiService>()) {
        final res =
            await Get.find<BillApiService>().createBill(payload: payload);
        final data = res.data;
        if (data is Map<String, dynamic>) {
          final inner = data['bill'] is Map<String, dynamic>
              ? data['bill'] as Map<String, dynamic>
              : (data['data'] is Map<String, dynamic>
                  ? data['data'] as Map<String, dynamic>
                  : data);
          billMap = Map<String, dynamic>.from(inner);
          createdOnServer = true;
        }
      }
    } catch (_) {
      // Offline / unauthenticated billing: fall back to a local bill record.
      billMap = {};
      createdOnServer = false;
    }

    try {
      final resolvedAmount =
          (billMap['totalAmount'] ?? billMap['amount'] ?? totalAmount);
      final resolvedNumber =
          (billMap['billNumber'] ??
                  billMap['billNo'] ??
                  billMap['id'] ??
                  '#BIL${DateTime.now().millisecondsSinceEpoch % 100000}')
              .toString();

      final normalizedBill = <String, dynamic>{
        'billNumber': resolvedNumber.startsWith('#')
            ? resolvedNumber
            : '#$resolvedNumber',
        'totalAmount': resolvedAmount,
        'cashbackAmount':
            billMap['cashbackAmount'] ??
            billMap['cashback'] ??
            (totalAmount * 0.05),
        'commissionAmount':
            billMap['commissionAmount'] ??
            billMap['commission'] ??
            (totalAmount * 0.005),
        'paymentMethod': billMap['paymentMethod'] ?? paymentMethod.value,
        'createdAt': billMap['createdAt'] ?? DateTime.now().toIso8601String(),
        'customerName': customerName.value.isNotEmpty
            ? customerName.value
            : (billMap['customerName'] ?? customerPhone.value),
        'status': billMap['status'] ?? 'Paid',
        'synced': createdOnServer,
      };
      if (!createdOnServer) {
        normalizedBill['billNumber'] = '#IND${DateTime.now().millisecondsSinceEpoch % 1000000}';
      }

      bills.insert(0, normalizedBill);
      _saveCachedBills();
      resetBillDraft();

      Get.toNamed(AppRoutes.billSuccess, arguments: normalizedBill);
    } catch (e) {
      createError.value = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Bill Failed',
        createError.value.isNotEmpty
            ? createError.value
            : 'Unable to generate bill. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _apiRange(String range) {
    switch (range) {
      case 'Today':
        return 'today';
      case 'This Week':
        return 'week';
      case 'This Month':
        return 'month';
      default:
        return null;
    }
  }

  void setHistoryRange(String range) {
    selectedRange.value = range;
    loadBills();
  }

  Future<void> loadBills() async {
    if (!Get.isRegistered<BillApiService>()) return;
    isLoadingHistory.value = true;
    historyError.value = '';
    try {
      final res = await Get.find<BillApiService>().getBills(
        search: searchQuery.value.trim(),
        range: _apiRange(selectedRange.value),
      );
      final data = res.data;
      List<dynamic> rawList = const [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        if (data['bills'] is List) {
          rawList = data['bills'] as List;
        } else if (data['data'] is List) {
          rawList = data['data'] as List;
        } else if (data['data'] is Map && data['data']['bills'] is List) {
          rawList = data['data']['bills'] as List;
        }
      }
      if (rawList.isNotEmpty) {
        bills.assignAll(
          rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
        _saveCachedBills();
      }
    } catch (_) {
      // Backend does not expose a GET /bills list endpoint (404);
      // keep cached/locally created bills without showing an error banner.
      if (bills.isEmpty) {
        _loadCachedBills();
      }
    } finally {
      isLoadingHistory.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredBills {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return bills;
    return bills.where((b) {
      final id = (b['billNumber'] ?? b['billNo'] ?? b['id'] ?? '')
          .toString()
          .toLowerCase();
      final customer = (b['customerName'] ?? b['customerPhone'] ?? '')
          .toString()
          .toLowerCase();
      return id.contains(q) || customer.contains(q);
    }).toList();
  }
}
