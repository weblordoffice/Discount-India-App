// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/bill_api_service.dart';

/// Controller for Customer Bill History and Digital Receipt lookup.
class BillsController extends GetxController {
  final isLoading = false.obs;
  final isLoadingReceipt = false.obs;
  final selectedTab = 'All'.obs;

  final bills = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    refreshBills();
  }

  List<Map<String, dynamic>> get filteredBills {
    if (selectedTab.value == 'All') return bills;
    return bills.where((b) => b['category'] == selectedTab.value).toList();
  }

  Future<void> refreshBills() async {
    if (!Get.isRegistered<BillApiService>()) return;
    isLoading.value = true;
    try {
      final response = await Get.find<BillApiService>().getBills();
      final data = response.data;
      List<dynamic> rawList = const [];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        final candidate = data['bills'] ??
            (data['data'] is List
                ? data['data']
                : (data['data'] is Map ? data['data']['bills'] : null));
        if (candidate is List) {
          rawList = candidate;
        }
      }
      bills.assignAll(
        rawList.whereType<Map<String, dynamic>>().map((b) {
          final storeMap = b['store'] is Map<String, dynamic>
              ? b['store'] as Map<String, dynamic>
              : const <String, dynamic>{};
          final billNo =
              (b['billNumber'] ?? b['_id'] ?? b['id'] ?? '').toString();
          final amount = b['totalAmount'] ?? b['amount'] ?? 0;
          final cashback = b['cashbackAmount'] ?? b['cashback'] ?? 0;
          final rawStatus =
              (b['paymentStatus'] ?? b['status'] ?? 'completed')
                  .toString()
                  .toLowerCase();
          final isPending = rawStatus == 'pending';
          final statusLabel = isPending ? 'Pending' : 'Completed';
          final itemsList = b['items'] is List ? b['items'] as List : const [];
          final storeName =
              (b['storeName'] ?? storeMap['name'] ?? 'Store').toString();
          final rawDate = (b['createdAt'] ?? b['date'] ?? '').toString();
          final shortDate =
              rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;

          return {
            'id': (b['_id'] ?? b['id'] ?? '').toString(),
            'billNo': billNo.startsWith('#') ? billNo : '#$billNo',
            'store': storeName,
            'storeName': storeName,
            'amount': '₹$amount',
            'cashback': '₹$cashback',
            'date': shortDate,
            'status': statusLabel,
            'category': statusLabel,
            'items': '${itemsList.length} Items',
            'icon': isPending
                ? Icons.pending_actions_rounded
                : Icons.receipt_long_rounded,
            'color': isPending
                ? const Color(0xFFF57C00)
                : const Color(0xFF1E8E3E),
          };
        }).toList(),
      );
    } catch (_) {
      bills.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, String>?> fetchReceipt(String billNumber) async {
    isLoadingReceipt.value = true;
    try {
      if (!Get.isRegistered<BillApiService>()) return null;
      final cleanNo = billNumber.replaceAll('#', '');
      final response = await Get.find<BillApiService>().getReceipt(
        billNumber: cleanNo,
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final receipt = data['receipt'] is Map<String, dynamic>
            ? data['receipt'] as Map<String, dynamic>
            : (data['data'] is Map<String, dynamic>
                ? data['data'] as Map<String, dynamic>
                : data);
        if (receipt.isNotEmpty) {
          return {
            if (receipt['storeName'] != null)
              'storeName': receipt['storeName'].toString(),
            if (receipt['totalAmount'] != null || receipt['amount'] != null)
              'amount': '₹${receipt['totalAmount'] ?? receipt['amount']}',
            if (receipt['billNumber'] != null)
              'billNo': '#${receipt['billNumber']}',
          };
        }
      }
    } catch (_) {
      // No fallback receipt when offline
    } finally {
      isLoadingReceipt.value = false;
    }
    return null;
  }
}
