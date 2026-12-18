// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'wallet_controller.dart';

class WithdrawMoneyScreen extends StatefulWidget {
  const WithdrawMoneyScreen({super.key});

  @override
  State<WithdrawMoneyScreen> createState() => _WithdrawMoneyScreenState();
}

class _WithdrawMoneyScreenState extends State<WithdrawMoneyScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final TextEditingController _amountController =
      TextEditingController(text: '500');
  String _selectedPayoutMethod = 'bank_transfer';

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  final List<String> _quickAmounts = const ['100', '500', '1000'];

  @override
  void initState() {
    super.initState();
    _controller.loadWallet();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(10),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.w(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Withdraw Money',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(20),
                8,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Soft Blush-Red Available Balance Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(20)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFF0),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          border: Border.all(
                            color: const Color(0xFFF6C6CA),
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 30,
                              backgroundColor: _primaryRed,
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            SizedBox(width: Responsive.w(18)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Available Balance',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15),
                                      fontWeight: FontWeight.w600,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Obx(
                                    () => Text(
                                      _controller.formattedBalance,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(30),
                                        fontWeight: FontWeight.w900,
                                        color: _navy,
                                        height: 1.05,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 3. White Form Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(18)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.08),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enter Amount',
                              style: TextStyle(
                                fontSize: Responsive.sp(15.5),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),

                            // Amount Input
                            TextField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: TextStyle(
                                fontSize: Responsive.sp(22),
                                fontWeight: FontWeight.w900,
                                color: _navy,
                              ),
                              decoration: InputDecoration(
                                prefixIcon: Container(
                                  width: 48,
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF3F6F9),
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    '₹',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(22),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(12)),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D7DE),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(12)),
                                  borderSide: const BorderSide(
                                    color: _primaryRed,
                                    width: 1.6,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: Responsive.h(14)),

                            // Quick Amount Chips
                            Row(
                              children: _quickAmounts.map((amt) {
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: OutlinedButton(
                                      onPressed: () => setState(
                                        () => _amountController.text = amt,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _navy,
                                        side: const BorderSide(
                                          color: Color(0xFFD0D7DE),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(22),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 10,
                                        ),
                                      ),
                                      child: Text(
                                        '₹$amt',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: Responsive.sp(14),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            SizedBox(height: Responsive.h(20)),

                            Text(
                              'Withdraw To',
                              style: TextStyle(
                                fontSize: Responsive.sp(15.5),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),

                            // Dynamic Payout Destination Dropdown (Bank / UPI)
                            Obx(() {
                              final options = <Map<String, String>>[];
                              if (_controller.bankName.value.isNotEmpty ||
                                  _controller.maskedAccount.value.isNotEmpty) {
                                final label =
                                    '${_controller.bankName.value} ${_controller.maskedAccount.value}'
                                        .trim();
                                options.add({
                                  'method': 'bank_transfer',
                                  'label': label.isNotEmpty
                                      ? label
                                      : 'Bank Account',
                                });
                              }
                              if (_controller.upiId.value.isNotEmpty) {
                                options.add({
                                  'method': 'upi',
                                  'label': 'UPI (${_controller.upiId.value})',
                                });
                              }

                              if (options.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6F8FB),
                                    borderRadius:
                                        BorderRadius.circular(Responsive.r(12)),
                                    border: Border.all(
                                      color: const Color(0xFFD0D7DE),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'No bank account or UPI linked yet.',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF5A6B7C),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () async {
                                                await Get.toNamed(
                                                  AppRoutes.bankDetails,
                                                );
                                                _controller.loadWallet();
                                              },
                                              child: const Text('Link Bank'),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () async {
                                                await Get.toNamed(
                                                  AppRoutes.upiSetup,
                                                );
                                                _controller.loadWallet();
                                              },
                                              child: const Text('Link UPI'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final activeMethod = options.any(
                                (o) => o['method'] == _selectedPayoutMethod,
                              )
                                  ? _selectedPayoutMethod
                                  : options.first['method']!;

                              return Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: const Color(0xFFD0D7DE),
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(12)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: activeMethod,
                                    isExpanded: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: _navy,
                                    ),
                                    items: options.map((opt) {
                                      final isUpi = opt['method'] == 'upi';
                                      return DropdownMenuItem(
                                        value: opt['method'],
                                        child: Row(
                                          children: [
                                            Icon(
                                              isUpi
                                                  ? Icons.bolt_rounded
                                                  : Icons
                                                      .account_balance_rounded,
                                              color: _primaryRed,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                opt['label']!,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: Responsive.sp(15),
                                                  fontWeight: FontWeight.w700,
                                                  color: _navy,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => _selectedPayoutMethod = val,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 4. Withdraw Now CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: Obx(
                          () => ElevatedButton(
                            onPressed: _controller.isSubmitting.value
                                ? null
                                : () async {
                                    final amtText =
                                        _amountController.text.trim();
                                    final amt = double.tryParse(amtText) ?? 0;
                                    if (amt < 50) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Minimum withdrawal is ₹50',
                                          ),
                                          backgroundColor: _primaryRed,
                                        ),
                                      );
                                      return;
                                    }
                                    final hasBank =
                                        _controller.bankName.value.isNotEmpty ||
                                        _controller
                                            .maskedAccount.value.isNotEmpty;
                                    final hasUpi =
                                        _controller.upiId.value.isNotEmpty;
                                    if (!hasBank && !hasUpi) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please link a Bank Account or UPI first.',
                                          ),
                                          backgroundColor: _primaryRed,
                                        ),
                                      );
                                      return;
                                    }
                                    final methodToSend =
                                        (_selectedPayoutMethod == 'upi' &&
                                                hasUpi)
                                            ? 'upi'
                                            : (hasBank
                                                ? 'bank_transfer'
                                                : 'upi');
                                    final ok =
                                        await _controller.withdrawMoney(
                                      amount: amt,
                                      method: methodToSend,
                                    );
                                    if (!context.mounted) return;
                                    if (ok) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Withdrawal of ₹$amtText initiated!',
                                          ),
                                          backgroundColor:
                                              const Color(0xFF138808),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            _controller.withdrawError.value
                                                    .isNotEmpty
                                                ? _controller
                                                    .withdrawError.value
                                                : 'Withdrawal failed.',
                                          ),
                                          backgroundColor: _primaryRed,
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shadowColor: _primaryRed.withValues(alpha: 0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                            ),
                            child: _controller.isSubmitting.value
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Withdraw Now',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(17),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: Color(0xFF5A6B7C),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Processing time: 1-2 hours',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Responsive.sp(13.5),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF5A6B7C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
