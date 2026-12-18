import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../data/services/payment_api_service.dart';
import '../constants/api_constants.dart';
import '../constants/storage_keys.dart';

/// Wraps Razorpay Checkout SDK with backend `/payments/config`,
/// `/payments/create-order`, and `/payments/verify` orchestration.
class RazorpayService extends GetxService {
  late final Razorpay _razorpay;
  Completer<bool>? _pendingCompleter;
  final isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }

  /// Starts a Razorpay checkout flow for [amount] (in INR).
  /// Returns `true` when payment succeeds and backend signature verification passes.
  Future<bool> startCheckout({
    required double amount,
    required String purpose,
    String referenceId = '',
    String description = 'Discount India Payment',
  }) async {
    if (amount <= 0) {
      Get.snackbar('Invalid Amount', 'Please enter an amount greater than ₹0.');
      return false;
    }
    if (isProcessing.value) return false;

    isProcessing.value = true;
    try {
      final paymentApi = Get.find<PaymentApiService>();

      // 1. Fetch Razorpay keyId from /payments/config (fallback to test keyId if needed)
      String keyId = ApiConstants.razorpayFallbackTestKeyId;
      String currency = 'INR';
      try {
        final cfgRes = await paymentApi.getConfig();
        final cfg = cfgRes.data;
        if (cfg is Map<String, dynamic>) {
          final payload = cfg['data'] is Map<String, dynamic>
              ? cfg['data'] as Map<String, dynamic>
              : cfg;
          final serverKey = payload['keyId']?.toString().trim() ?? '';
          if (serverKey.isNotEmpty) {
            keyId = serverKey;
          }
          final serverCurrency = payload['currency']?.toString().trim() ?? '';
          if (serverCurrency.isNotEmpty) {
            currency = serverCurrency;
          }
        }
      } catch (_) {
        // Use fallback test keyId when config endpoint is unreachable
      }

      // 2. Create Razorpay order on backend
      final orderRes = await paymentApi.createOrder(
        amount: amount,
        purpose: purpose,
        referenceId: referenceId,
      );
      final orderBody = orderRes.data;
      if (orderBody is! Map<String, dynamic>) {
        Get.snackbar('Payment Error', 'Invalid order response from server.');
        return false;
      }
      final payload = orderBody['data'] is Map<String, dynamic>
          ? orderBody['data'] as Map<String, dynamic>
          : orderBody;
      final orderMap = payload['order'] is Map<String, dynamic>
          ? payload['order'] as Map<String, dynamic>
          : payload;

      final orderId =
          (orderMap['orderId'] ?? orderMap['id'] ?? '').toString().trim();
      final orderAmountRaw = orderMap['amount'];
      final int amountInPaise = orderAmountRaw is num
          ? orderAmountRaw.round()
          : (amount * 100).round();
      final orderKeyId = payload['keyId']?.toString().trim() ?? '';
      if (orderKeyId.isNotEmpty) {
        keyId = orderKeyId;
      }
      final orderCurrency =
          (orderMap['currency'] ?? currency).toString().trim();

      if (orderId.isEmpty) {
        Get.snackbar('Payment Error', 'Unable to create Razorpay order.');
        return false;
      }

      // 3. Prefill user contact & email from storage
      final storage = Get.isRegistered<GetStorage>()
          ? Get.find<GetStorage>()
          : null;
      final profile = storage?.read<dynamic>(StorageKeys.userProfile);
      final String contact = profile is Map
          ? (profile['phone'] ?? profile['mobile'] ?? '').toString()
          : '';
      final String email =
          profile is Map ? (profile['email'] ?? '').toString() : '';
      final String name =
          profile is Map ? (profile['name'] ?? '').toString() : '';

      // 4. Open Razorpay Checkout SDK
      _pendingCompleter = Completer<bool>();
      final options = <String, dynamic>{
        'key': keyId,
        'amount': amountInPaise,
        'currency': orderCurrency.isNotEmpty ? orderCurrency : 'INR',
        'name': 'Discount India',
        'description': description,
        'order_id': orderId,
        'prefill': {
          if (contact.isNotEmpty) 'contact': contact,
          if (email.isNotEmpty) 'email': email,
          if (name.isNotEmpty) 'name': name,
        },
        'theme': {'color': '#E30613'},
      };

      _razorpay.open(options);
      return await _pendingCompleter!.future;
    } catch (e) {
      Get.snackbar(
        'Payment Failed',
        'Could not initiate payment. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final completer = _pendingCompleter;
    _pendingCompleter = null;
    try {
      final orderId = response.orderId ?? '';
      final paymentId = response.paymentId ?? '';
      final signature = response.signature ?? '';

      await Get.find<PaymentApiService>().verifyPayment(
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
      );

      Get.snackbar(
        'Payment Successful',
        'Your payment has been verified.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1E8E3E),
        colorText: Colors.white,
      );
      completer?.complete(true);
    } catch (_) {
      Get.snackbar(
        'Verification Failed',
        'Payment received, but server verification failed.',
        snackPosition: SnackPosition.BOTTOM,
      );
      completer?.complete(false);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final completer = _pendingCompleter;
    _pendingCompleter = null;
    Get.snackbar(
      'Payment Cancelled',
      response.message?.isNotEmpty == true
          ? response.message!
          : 'Payment was not completed.',
      snackPosition: SnackPosition.BOTTOM,
    );
    completer?.complete(false);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    final walletName = response.walletName ?? 'External Wallet';
    Get.snackbar(
      'External Wallet',
      'Redirecting to $walletName...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
