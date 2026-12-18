import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../data/services/wallet_api_service.dart';

/// GetX controller for Merchant Settlement Ledger, Bank/UPI Linking, and Payouts.
class MerchantWalletController extends GetxController {
  final isLoading = false.obs;
  final isWithdrawing = false.obs;
  final isLinking = false.obs;
  final errorMessage = ''.obs;

  final availableBalance = 0.0.obs;
  final totalSales = 0.0.obs;
  final platformCommission = 0.0.obs;
  final netSettlement = 0.0.obs;

  final transactions = <Map<String, dynamic>>[].obs;
  final bankAccounts = <String>[].obs;
  final upiIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadWallet();
  }

  String formatMoney(double val) {
    return val % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(2);
  }

  Future<void> loadWallet() async {
    if (!Get.isRegistered<WalletApiService>()) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<WalletApiService>().getWallet();
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final payload = data['wallet'] is Map<String, dynamic>
            ? data['wallet'] as Map<String, dynamic>
            : (data['data'] is Map<String, dynamic>
                ? data['data'] as Map<String, dynamic>
                : data);

        final bal = (payload['balance'] ??
                payload['availableBalance'] ??
                payload['walletBalance'] ??
                0)
            as num;
        availableBalance.value = bal.toDouble();

        final sales = (payload['totalSales'] ?? bal) as num;
        totalSales.value = sales.toDouble();

        final comm =
            (payload['commission'] ?? payload['platformCommission']) as num?;
        platformCommission.value =
            comm?.toDouble() ?? (totalSales.value * 0.005);

        final net = (payload['netSettlement'] ?? payload['netAmount']) as num?;
        netSettlement.value =
            net?.toDouble() ?? (totalSales.value - platformCommission.value);

        final rawTx = payload['transactions'] ?? payload['ledger'] ?? [];
        if (rawTx is List) {
          transactions.assignAll(
            rawTx.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
          );
        }

        final parsedBanks = <String>[];
        if (payload['bankDetails'] is Map) {
          final b = payload['bankDetails'] as Map;
          final bankName = (b['bankName'] ?? 'Bank').toString();
          final accNo = (b['accountNumber'] ?? '').toString();
          final last4 = accNo.length >= 4
              ? accNo.substring(accNo.length - 4)
              : accNo;
          if (accNo.isNotEmpty) {
            parsedBanks.add('$bankName ****$last4');
          }
        }
        if (payload['bankAccounts'] is List) {
          for (final item in payload['bankAccounts'] as List) {
            if (item is Map) {
              final bankName = (item['bankName'] ?? 'Bank').toString();
              final accNo = (item['accountNumber'] ?? '').toString();
              final last4 = accNo.length >= 4
                  ? accNo.substring(accNo.length - 4)
                  : accNo;
              parsedBanks.add('$bankName ****$last4');
            } else {
              parsedBanks.add(item.toString());
            }
          }
        }
        bankAccounts.assignAll(parsedBanks.toSet().toList());

        final parsedUpi = <String>[];
        if (payload['upiId'] != null &&
            payload['upiId'].toString().trim().isNotEmpty) {
          parsedUpi.add(payload['upiId'].toString().trim());
        }
        if (payload['upiIds'] is List) {
          for (final u in payload['upiIds'] as List) {
            final s = u.toString().trim();
            if (s.isNotEmpty) parsedUpi.add(s);
          }
        }
        upiIds.assignAll(parsedUpi.toSet().toList());
      }
    } catch (_) {
      errorMessage.value = 'Unable to load wallet & settlement ledger';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> linkBank({
    required String holderName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
  }) async {
    if (!Get.isRegistered<WalletApiService>()) return false;
    isLinking.value = true;
    try {
      await Get.find<WalletApiService>().linkBankDetails(
        accountHolderName: holderName.trim(),
        accountNumber: accountNumber.trim(),
        ifscCode: ifscCode.trim().toUpperCase(),
        bankName: bankName.trim(),
      );
      await loadWallet();
      return true;
    } catch (_) {
      Get.snackbar(
        'Link Failed',
        'Could not link bank account',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLinking.value = false;
    }
  }

  Future<bool> linkUpi({required String upiId}) async {
    if (!Get.isRegistered<WalletApiService>()) return false;
    isLinking.value = true;
    try {
      await Get.find<WalletApiService>().linkUpi(upiId: upiId.trim());
      await loadWallet();
      return true;
    } catch (_) {
      Get.snackbar(
        'Link Failed',
        'Could not link UPI ID',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLinking.value = false;
    }
  }

  Future<bool> withdraw({
    required double amount,
    required String method,
  }) async {
    if (amount < 50) {
      Get.snackbar(
        'Minimum ₹50',
        'Minimum withdrawal amount is ₹50',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
    if (!Get.isRegistered<WalletApiService>() || isWithdrawing.value) {
      return false;
    }
    isWithdrawing.value = true;
    try {
      final payoutMethod =
          method.trim().toLowerCase() == 'upi' ? 'upi' : 'bank_transfer';
      await Get.find<WalletApiService>().withdraw(
        amount: amount,
        method: payoutMethod,
      );
      await loadWallet();
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : 'Unable to process withdrawal right now';
      Get.snackbar(
        'Withdrawal Failed',
        msg,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (_) {
      Get.snackbar(
        'Withdrawal Failed',
        'Unable to process withdrawal right now',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isWithdrawing.value = false;
    }
  }
}
