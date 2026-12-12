import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/custom_snackbar.dart';
import 'data/merchant_mock_data.dart';

class MerchantController extends GetxController {
  final RxList<MerchantProduct> products =
      MerchantMockData.products.obs;
  final RxList<DeliveryOrder> orders = MerchantMockData.orders.obs;
  final RxList<AdCampaignItem> campaigns = MerchantMockData.campaigns.obs;

  final RxString inventoryCategory = 'All'.obs;
  final RxString inventoryQuery = ''.obs;
  final RxString orderFilter = 'Pending'.obs;
  final RxString reservationFilter = 'Pending'.obs;
  final RxString campaignFilter = 'All'.obs;

  final RxInt availableBalance = 12560.obs;
  final RxString withdrawMethod = 'Bank'.obs;
  final RxString selectedBank = 'HDFC Bank ****4321'.obs;

  List<MerchantProduct> get filteredProducts {
    final q = inventoryQuery.value.trim().toLowerCase();
    return products.where((p) {
      final catOk =
          inventoryCategory.value == 'All' ||
          p.category == inventoryCategory.value;
      final qOk = q.isEmpty || p.name.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
  }

  List<DeliveryOrder> get filteredOrders {
    return orders.where((o) => o.status == orderFilter.value).toList();
  }

  List<ReservationItem> get filteredReservations {
    if (reservationFilter.value == 'Completed') {
      return MerchantMockData.reservations
          .where((r) => r.status == 'Confirmed')
          .toList();
    }
    return MerchantMockData.reservations;
  }

  List<AdCampaignItem> get filteredCampaigns {
    if (campaignFilter.value == 'All') return campaigns;
    return campaigns.where((c) => c.status == campaignFilter.value).toList();
  }

  void updateProductPrice(String productId, int newPrice) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      products[idx] = products[idx].copyWith(price: newPrice);
      CustomSnackbar.success(
        '${products[idx].name} price updated to ₹$newPrice.',
        title: 'Price Updated',
      );
    }
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      orders[idx] = orders[idx].copyWith(status: newStatus);
      CustomSnackbar.success(
        'Order $orderId marked as $newStatus.',
        title: 'Status Updated',
      );
    }
  }

  void createCampaign(String title, String offerDetails) {
    campaigns.insert(
      0,
      AdCampaignItem(
        title: title,
        offerLine: offerDetails,
        status: 'Active',
        impressions: '0',
        clicks: '0',
        ctr: '0.0%',
        gradientColors: const [Color(0xFF0E45D4), Color(0xFF2B67F6)],
      ),
    );
    CustomSnackbar.success(
      '"$title" campaign is now live!',
      title: 'Campaign Created',
    );
  }

  void withdrawFunds(int amount) {
    if (amount <= 0 || amount > availableBalance.value) {
      CustomSnackbar.error(
        'Enter a valid amount up to ₹${availableBalance.value}.',
        title: 'Invalid Amount',
      );
      return;
    }
    availableBalance.value -= amount;
    CustomSnackbar.success(
      '₹$amount withdrawal initiated via ${withdrawMethod.value}.',
      title: 'Transfer Initiated',
    );
  }
}
