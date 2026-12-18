import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 12 (Digital Wallet & Payouts) & Module 13 (Shared Family Wallet Pool).
class WalletApiService extends GetxService {
  final DioClient _client;

  WalletApiService(this._client);

  /// GET /api/v1/wallet
  Future<Response<dynamic>> getWallet() {
    return _client.get(ApiConstants.wallet);
  }

  /// GET /api/v1/wallet/transactions
  Future<Response<dynamic>> getTransactions() {
    return _client.get(ApiConstants.walletTransactions);
  }

  /// POST /api/v1/wallet/bank-details
  Future<Response<dynamic>> linkBankDetails({
    required String accountHolderName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
  }) {
    return _client.post(
      ApiConstants.walletBankDetails,
      data: {
        'accountHolder': accountHolderName,
        'accountHolderName': accountHolderName,
        'accountNumber': accountNumber,
        'ifscCode': ifscCode,
        'bankName': bankName,
      },
    );
  }

  /// POST /api/v1/wallet/upi
  Future<Response<dynamic>> linkUpi({required String upiId}) {
    return _client.post(
      ApiConstants.walletUpi,
      data: {'upiId': upiId},
    );
  }

  /// POST /api/v1/wallet/withdraw (minimum ₹50.00)
  /// [method] must be `'bank_transfer'` or `'upi'`.
  Future<Response<dynamic>> withdraw({
    required double amount,
    required String method,
  }) {
    return _client.post(
      ApiConstants.walletWithdraw,
      data: {'amount': amount, 'payoutMethod': method},
    );
  }

  /// GET /api/v1/wallet/family
  Future<Response<dynamic>> getFamilyWallet() {
    return _client.get(ApiConstants.familyWallet);
  }

  /// POST /api/v1/wallet/family/members
  Future<Response<dynamic>> addFamilyMember({
    required String mobile,
    required String name,
    required String relationship,
  }) {
    return _client.post(
      ApiConstants.familyMembers,
      data: {
        'phone': mobile,
        'mobile': mobile,
        'name': name,
        'relationship': relationship,
      },
    );
  }

  /// DELETE /api/v1/wallet/family/members/:memberId
  Future<Response<dynamic>> removeFamilyMember({required String memberId}) {
    return _client.delete(ApiConstants.familyMemberById(memberId));
  }

  /// POST /api/v1/wallet/family/transfer
  Future<Response<dynamic>> transferToFamilyWallet({required double amount}) {
    return _client.post(
      ApiConstants.familyWalletTransfer,
      data: {'amount': amount},
    );
  }
}
