import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../core/services/razorpay_service.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/payment_api_service.dart';
import '../../data/services/wallet_api_service.dart';

/// Shared GetX controller for Wallet, Bank/UPI Payouts & Family Wallet Pool.
class WalletController extends GetxController {
  final isLoading = false.obs;
  final isSubmitting = false.obs;

  final balance = 0.0.obs;
  final familyBalance = 0.0.obs;
  final bankName = ''.obs;
  final maskedAccount = ''.obs;
  final upiId = ''.obs;
  final withdrawError = ''.obs;

  final transactions = <Map<String, dynamic>>[].obs;
  final paymentHistory = <Map<String, dynamic>>[].obs;
  final familyMembers = <Map<String, String>>[].obs;

  String get formattedBalance => _formatCurrency(balance.value);
  String get formattedFamilyBalance => _formatCurrency(familyBalance.value);

  String _formatCurrency(double amount) {
    final val = amount.round().toString();
    if (val.length <= 3) return '₹$val';
    final prefix = val.substring(0, val.length - 3);
    final suffix = val.substring(val.length - 3);
    return '₹$prefix,$suffix';
  }

  @override
  void onInit() {
    super.onInit();
    loadWallet();
  }

  Future<void> loadWallet() async {
    isLoading.value = true;
    try {
      if (!Get.isRegistered<WalletApiService>()) return;
      final walletApi = Get.find<WalletApiService>();
      final response = await walletApi.getWallet();
      final data = response.data;
      List<dynamic>? txList;
      if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        final walletMap = payload['wallet'] is Map<String, dynamic>
            ? payload['wallet'] as Map<String, dynamic>
            : payload;
        final rawBal = walletMap['balance'] ??
            walletMap['walletBalance'] ??
            walletMap['availableBalance'] ??
            payload['balance'] ??
            payload['walletBalance'];
        final parsedBal = _toDouble(rawBal);
        if (parsedBal != null) {
          balance.value = parsedBal;
        }
        final bankMap = walletMap['bankDetails'] is Map<String, dynamic>
            ? walletMap['bankDetails'] as Map<String, dynamic>
            : (payload['bankDetails'] is Map<String, dynamic>
                ? payload['bankDetails'] as Map<String, dynamic>
                : null);
        if (bankMap != null) {
          final bName = (bankMap['bankName'] ?? '').toString().trim();
          final accNo = (bankMap['accountNumber'] ?? '').toString().trim();
          if (bName.isNotEmpty) bankName.value = bName;
          if (accNo.length >= 4) {
            maskedAccount.value =
                '**** **** ${accNo.substring(accNo.length - 4)}';
          }
        }
        final upi = (walletMap['upiId'] ?? payload['upiId'] ?? '')
            .toString()
            .trim();
        if (upi.isNotEmpty) {
          upiId.value = upi;
        }
        if (walletMap['transactions'] is List) {
          txList = walletMap['transactions'] as List;
        } else if (payload['transactions'] is List) {
          txList = payload['transactions'] as List;
        }
      }

      try {
        final txResponse = await walletApi.getTransactions();
        final txData = txResponse.data;
        if (txData is List) {
          txList = txData;
        } else if (txData is Map<String, dynamic>) {
          final candidate = txData['transactions'] ??
              (txData['data'] is List
                  ? txData['data']
                  : (txData['data'] is Map
                      ? txData['data']['transactions']
                      : null));
          if (candidate is List) {
            txList = candidate;
          }
        }
      } catch (_) {
        // Fallback to transactions embedded in /wallet response
      }

      if (txList != null) {
        transactions.assignAll(
          txList.whereType<Map<String, dynamic>>().map((tx) {
            final type = (tx['type'] ?? '').toString().toLowerCase();
            final isCredit = type == 'credit' || tx['isCredit'] == true;
            final amt = tx['amount'] ?? 0;
            return {
              'title': (tx['title'] ?? tx['description'] ?? 'Transaction')
                  .toString(),
              'time': (tx['createdAt'] ?? '').toString(),
              'amount': '${isCredit ? '+' : '-'} ₹$amt',
              'isCredit': isCredit,
            };
          }).toList(),
        );
      }
    } catch (_) {
      // Keep empty when offline or unauthenticated
    } finally {
      isLoading.value = false;
    }
    loadPaymentHistory();
  }

  Future<bool> addMoneyToWallet(double amount) async {
    if (!Get.isRegistered<RazorpayService>()) return false;
    final success = await Get.find<RazorpayService>().startCheckout(
      amount: amount,
      purpose: 'wallet_topup',
      description: 'Wallet Top-Up (₹${amount.round()})',
    );
    if (success) {
      await loadWallet();
    }
    return success;
  }

  Future<void> loadPaymentHistory() async {
    if (!Get.isRegistered<PaymentApiService>()) return;
    try {
      final response = await Get.find<PaymentApiService>().getPaymentHistory();
      final data = response.data;
      List<dynamic> list = const [];
      if (data is List) {
        list = data;
      } else if (data is Map<String, dynamic>) {
        final candidate = data['payments'] ??
            data['history'] ??
            (data['data'] is List
                ? data['data']
                : (data['data'] is Map ? data['data']['payments'] : null));
        if (candidate is List) {
          list = candidate;
        }
      }
      paymentHistory.assignAll(
        list.whereType<Map<String, dynamic>>().toList(),
      );
    } catch (_) {
      // Ignore when offline or unauthenticated
    }
  }

  Future<bool> linkBank({
    required String holder,
    required String accountNumber,
    required String ifsc,
    required String bank,
  }) async {
    isSubmitting.value = true;
    try {
      if (Get.isRegistered<WalletApiService>()) {
        await Get.find<WalletApiService>().linkBankDetails(
          accountHolderName: holder,
          accountNumber: accountNumber,
          ifscCode: ifsc,
          bankName: bank,
        );
      }
      bankName.value = bank;
      if (accountNumber.length >= 4) {
        maskedAccount.value =
            '**** **** ${accountNumber.substring(accountNumber.length - 4)}';
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> linkUpi(String newUpiId) async {
    isSubmitting.value = true;
    try {
      if (Get.isRegistered<WalletApiService>()) {
        await Get.find<WalletApiService>().linkUpi(upiId: newUpiId);
      }
      upiId.value = newUpiId;
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> withdrawMoney({
    required double amount,
    required String method,
  }) async {
    isSubmitting.value = true;
    withdrawError.value = '';
    try {
      final isLoggedIn =
          Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn;
      if (isLoggedIn && Get.isRegistered<WalletApiService>()) {
        await Get.find<WalletApiService>().withdraw(
          amount: amount,
          method: method,
        );
        await loadWallet();
        return true;
      }
      // Offline / guest mode: update the local wallet immediately.
      if (amount > balance.value) {
        withdrawError.value = 'Insufficient wallet balance.';
        return false;
      }
      balance.value = balance.value - amount;
      transactions.insert(0, {
        'title': 'Withdrawal (${method == 'upi' ? 'UPI' : 'Bank'})',
        'time': 'Just now',
        'amount': '- ₹${amount.round()}',
        'isCredit': false,
      });
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        withdrawError.value = data['message'].toString();
      } else {
        withdrawError.value = 'Withdrawal failed. Please try again.';
      }
      return false;
    } catch (_) {
      withdrawError.value = 'Withdrawal failed. Please try again.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> loadFamilyWallet() async {
    try {
      if (!Get.isRegistered<WalletApiService>()) return;
      final response = await Get.find<WalletApiService>().getFamilyWallet();
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final payload = data['familyWallet'] is Map<String, dynamic>
            ? data['familyWallet'] as Map<String, dynamic>
            : (data['data'] is Map<String, dynamic>
                ? data['data'] as Map<String, dynamic>
                : data);
        final shared = _toDouble(
          payload['sharedBalance'] ?? payload['balance'],
        );
        if (shared != null) {
          familyBalance.value = shared;
        }
        final members = payload['members'] ?? data['members'];
        if (members is List) {
          familyMembers.assignAll(
            members.whereType<Map<String, dynamic>>().map((m) {
              final rel = (m['relationship'] ?? '').toString().trim();
              final phone = (m['mobile'] ?? m['phone'] ?? '').toString().trim();
              final spent = _toDouble(m['spentAmount'] ?? m['spent']);
              final limit = _toDouble(m['spendLimit'] ?? m['limit']);
              final sub = [
                if (rel.isNotEmpty) rel,
                if (phone.isNotEmpty) phone,
                if (spent != null) 'Spent: ₹${spent.round()}',
                if (limit != null) 'Limit: ₹${limit.round()}',
              ].join(' • ');
              return {
                'id': (m['_id'] ?? m['id'] ?? '').toString(),
                'name': (m['name'] ?? 'Member').toString(),
                'phone': sub.isNotEmpty ? sub : phone,
                'relationship': rel,
                'status': (m['status'] ??
                        (m['canSpend'] == true ? 'Can Spend' : 'Active'))
                    .toString(),
              };
            }).toList(),
          );
        }
      }
    } catch (_) {
      // Keep empty when offline
    }
  }

  Future<bool> addMember({
    required String name,
    required String phone,
    required String relationship,
  }) async {
    try {
      if (Get.isRegistered<WalletApiService>() &&
          Get.isRegistered<AuthApiService>() &&
          Get.find<AuthApiService>().isLoggedIn) {
        await Get.find<WalletApiService>().addFamilyMember(
          mobile: phone,
          name: name,
          relationship: relationship,
        );
      }
    } catch (_) {
      // Offline / guest mode: still save the invitation locally.
    }
    familyMembers.add({
      'id': 'fam_${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'phone': phone,
      'relationship': relationship,
      'status': 'Invited',
    });
    return true;
  }

  Future<bool> removeMember(String memberId) async {
    final isLocalOnly = memberId.isEmpty || memberId.startsWith('fam_');
    if (!isLocalOnly &&
        Get.isRegistered<WalletApiService>() &&
        Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn) {
      try {
        await Get.find<WalletApiService>().removeFamilyMember(
          memberId: memberId,
        );
      } catch (_) {
        return false;
      }
    }
    familyMembers.removeWhere((m) => m['id'] == memberId);
    return true;
  }

  Future<bool> transferToFamily(double amount) async {
    isSubmitting.value = true;
    try {
      if (Get.isRegistered<WalletApiService>()) {
        await Get.find<WalletApiService>().transferToFamilyWallet(
          amount: amount,
        );
      }
      if (amount > 0 && balance.value >= amount) {
        balance.value -= amount;
        familyBalance.value += amount;
        transactions.insert(0, {
          'title': 'Family Wallet Transfer',
          'time': 'Just now',
          'amount': '- ₹${amount.round()}',
          'isCredit': false,
        });
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  double? _toDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString().trim());
  }
}
