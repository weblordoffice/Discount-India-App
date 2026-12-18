// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'merchant_wallet_controller.dart';

/// Merchant payout withdrawal screen supporting Bank and UPI destinations.
class MerchantWithdrawScreen extends StatefulWidget {
  const MerchantWithdrawScreen({super.key});

  @override
  State<MerchantWithdrawScreen> createState() => _MerchantWithdrawScreenState();
}

class _MerchantWithdrawScreenState extends State<MerchantWithdrawScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  late final MerchantWalletController _controller;
  String _method = 'Bank';
  String? _selectedAccount;
  final TextEditingController _amountController = TextEditingController(
    text: '500',
  );

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantWalletController>()
        ? Get.find<MerchantWalletController>()
        : Get.put(MerchantWalletController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.loadWallet();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _switchMethod(String method) {
    setState(() {
      _method = method;
      final list = method == 'Bank'
          ? _controller.bankAccounts
          : _controller.upiIds;
      _selectedAccount = list.isNotEmpty ? list.first : null;
    });
  }

  void _showLinkDialog() {
    if (_method == 'Bank') {
      final holderCtrl = TextEditingController();
      final bankCtrl = TextEditingController();
      final accCtrl = TextEditingController();
      final ifscCtrl = TextEditingController();
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Link Bank Account'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: holderCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Account Holder Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bankCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bank Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Account Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ifscCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'IFSC Code',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (holderCtrl.text.trim().isEmpty ||
                    accCtrl.text.trim().isEmpty ||
                    ifscCtrl.text.trim().isEmpty) {
                  return;
                }
                final ok = await _controller.linkBank(
                  holderName: holderCtrl.text,
                  accountNumber: accCtrl.text,
                  ifscCode: ifscCtrl.text,
                  bankName: bankCtrl.text.trim().isEmpty
                      ? 'Bank'
                      : bankCtrl.text,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (ok && _controller.bankAccounts.isNotEmpty && mounted) {
                  setState(
                    () => _selectedAccount = _controller.bankAccounts.first,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Link'),
            ),
          ],
        ),
      );
    } else {
      final upiCtrl = TextEditingController();
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Link UPI ID'),
          content: TextField(
            controller: upiCtrl,
            decoration: const InputDecoration(
              labelText: 'UPI ID (e.g. store@okaxis)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (upiCtrl.text.trim().isEmpty) return;
                final ok = await _controller.linkUpi(upiId: upiCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                if (ok && _controller.upiIds.isNotEmpty && mounted) {
                  setState(() => _selectedAccount = _controller.upiIds.first);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Link'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _onWithdraw() async {
    final amt = double.tryParse(_amountController.text.trim()) ?? 0;
    final ok = await _controller.withdraw(amount: amt, method: _method);
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '₹${_controller.formatMoney(amt)} withdrawal requested via $_method',
        ),
        backgroundColor: const Color(0xFF1E8E3E),
      ),
    );
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.h(12),
              Responsive.w(16),
              Responsive.h(10),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back<void>(),
                  child: const CircleAvatar(
                    radius: 19,
                    backgroundColor: _navy,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Withdraw Money',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(38)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(28),
              ),
              child: ResponsiveContainer(
                child: Obx(() {
                  final accounts = _method == 'Bank'
                      ? _controller.bankAccounts
                      : _controller.upiIds;
                  final effectiveSelected = accounts.contains(_selectedAccount)
                      ? _selectedAccount
                      : (accounts.isNotEmpty ? accounts.first : null);

                  return Column(
                    children: [
                      // 2. Soft Blush-Red Balance Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(20)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFF0),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          border: Border.all(color: const Color(0xFFF6C6CA)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: Responsive.r(28),
                              backgroundColor: _primaryRed,
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: Responsive.sp(30),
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
                                  SizedBox(height: Responsive.h(4)),
                                  Text(
                                    '₹${_controller.formatMoney(_controller.availableBalance.value)}',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(29),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 3. White Method & Amount Form Card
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Select Method',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _showLinkDialog,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: Text(
                                    _method == 'Bank' ? 'Add Bank' : 'Add UPI',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: Responsive.h(8)),
                            Row(
                              children: [
                                _methodPill('Bank'),
                                SizedBox(width: Responsive.w(12)),
                                _methodPill('UPI'),
                              ],
                            ),
                            SizedBox(height: Responsive.h(16)),
                            if (accounts.isEmpty)
                              InkWell(
                                onTap: _showLinkDialog,
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(Responsive.w(14)),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFD0D7DE),
                                    ),
                                  ),
                                  child: Text(
                                    _method == 'Bank'
                                        ? 'Tap to link a Bank Account'
                                        : 'Tap to link a UPI ID',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14),
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1976D2),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(12),
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFD0D7DE),
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: effectiveSelected,
                                    isExpanded: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: _navy,
                                    ),
                                    items: accounts.map((acc) {
                                      return DropdownMenuItem(
                                        value: acc,
                                        child: Row(
                                          children: [
                                            Icon(
                                              _method == 'Bank'
                                                  ? Icons
                                                      .account_balance_rounded
                                                  : Icons.bolt_rounded,
                                              color: const Color(0xFF1976D2),
                                              size: Responsive.sp(22),
                                            ),
                                            SizedBox(width: Responsive.w(10)),
                                            Expanded(
                                              child: Text(
                                                acc,
                                                maxLines: 1,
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
                                        setState(() => _selectedAccount = val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            SizedBox(height: Responsive.h(18)),
                            Text(
                              'Enter Amount (Min ₹50)',
                              style: TextStyle(
                                fontSize: Responsive.sp(15.5),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),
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
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: Responsive.h(14),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD0D7DE),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: _primaryRed,
                                    width: 1.6,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 4. Withdraw Now CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: _controller.isWithdrawing.value
                              ? null
                              : _onWithdraw,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                Responsive.r(14),
                              ),
                            ),
                          ),
                          child: _controller.isWithdrawing.value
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

                      SizedBox(height: Responsive.h(14)),

                      // 5. Security Pill
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(16),
                          vertical: Responsive.h(8),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FD),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              color: const Color(0xFF1976D2),
                              size: Responsive.sp(18),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Flexible(
                              child: Text(
                                'Secure & Instant Transfer',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(13.5),
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodPill(String label) {
    final isSelected = _method == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchMethod(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: Responsive.h(44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? _primaryRed : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? _primaryRed : const Color(0xFFD5DEE7),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: Responsive.sp(15),
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : _navy,
            ),
          ),
        ),
      ),
    );
  }
}
