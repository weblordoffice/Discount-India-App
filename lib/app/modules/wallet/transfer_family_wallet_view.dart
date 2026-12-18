// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'wallet_controller.dart';

class TransferFamilyWalletScreen extends StatefulWidget {
  const TransferFamilyWalletScreen({super.key});

  @override
  State<TransferFamilyWalletScreen> createState() =>
      _TransferFamilyWalletScreenState();
}

class _TransferFamilyWalletScreenState
    extends State<TransferFamilyWalletScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final TextEditingController _amountController =
      TextEditingController(text: '500');
  final TextEditingController _noteController = TextEditingController();

  final List<String> _quickChips = const ['100', '500', '1000'];

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  @override
  void initState() {
    super.initState();
    _controller.loadWallet();
    _controller.loadFamilyWallet();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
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
                    'Transfer to Family Wallet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(20),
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
                10,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. You -> Family Transfer Avatars Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              const CircleAvatar(
                                radius: 36,
                                backgroundColor: Color(0xFFDCEAFB),
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 40,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You',
                                style: TextStyle(
                                  fontSize: Responsive.sp(14.5),
                                  fontWeight: FontWeight.w600,
                                  color: _navy,
                                ),
                              ),
                              Obx(
                                () => Text(
                                  _controller.formattedBalance,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: _primaryRed,
                            size: 36,
                          ),
                          Column(
                            children: [
                              const CircleAvatar(
                                radius: 36,
                                backgroundColor: Color(0xFFFFE5D9),
                                child: Icon(
                                  Icons.family_restroom_rounded,
                                  size: 40,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Family',
                                style: TextStyle(
                                  fontSize: Responsive.sp(14.5),
                                  fontWeight: FontWeight.w600,
                                  color: _navy,
                                ),
                              ),
                              Obx(
                                () => Text(
                                  _controller.formattedFamilyBalance,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 3. White Transfer Form Card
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

                            // Quick Chips
                            Row(
                              children: _quickChips.map((amt) {
                                final label = amt == '1000' ? '₹1,000' : '₹$amt';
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
                                          vertical: 10,
                                        ),
                                      ),
                                      child: Text(
                                        label,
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
                              'Add Note (Optional)',
                              style: TextStyle(
                                fontSize: Responsive.sp(15.5),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),

                            TextField(
                              controller: _noteController,
                              style: TextStyle(
                                fontSize: Responsive.sp(15),
                                color: _navy,
                              ),
                              decoration: InputDecoration(
                                hintText: 'e.g. For groceries',
                                hintStyle: TextStyle(
                                  color: const Color(0xFF8C9AA8),
                                  fontSize: Responsive.sp(14.5),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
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
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 4. Transfer Now CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: () async {
                            final amtText = _amountController.text.trim();
                            final amt = double.tryParse(amtText) ?? 0;
                            if (amt <= 0) return;
                            await _controller.transferToFamily(amt);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '₹$amtText transferred to Family Wallet!',
                                ),
                                backgroundColor: const Color(0xFF138808),
                              ),
                            );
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
                          child: Text(
                            'Transfer Now',
                            style: TextStyle(
                              fontSize: Responsive.sp(17),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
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
