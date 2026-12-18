import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 19: Payment Gateway (Razorpay) & Wallet Top-Up API.
class PaymentApiService extends GetxService {
  final DioClient _client;

  PaymentApiService(this._client);

  /// GET /api/v1/payments/config
  Future<Response<dynamic>> getConfig() {
    return _client.get(ApiConstants.paymentsConfig);
  }

  /// POST /api/v1/payments/create-order
  /// [purpose]: 'wallet_topup' | 'bill_payment' | 'merchant_subscription' | 'ad_campaign'
  Future<Response<dynamic>> createOrder({
    required double amount,
    required String purpose,
    String referenceId = '',
  }) {
    return _client.post(
      ApiConstants.paymentsCreateOrder,
      data: {
        'amount': amount,
        'purpose': purpose,
        'referenceId': referenceId,
      },
    );
  }

  /// POST /api/v1/payments/verify
  Future<Response<dynamic>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return _client.post(
      ApiConstants.paymentsVerify,
      data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
    );
  }

  /// GET /api/v1/payments/history
  Future<Response<dynamic>> getPaymentHistory() {
    return _client.get(ApiConstants.paymentsHistory);
  }
}
