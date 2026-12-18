// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';
import 'wallet_controller.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 1) {
      Get.toNamed(AppRoutes.stores);
    } else if (idx == 3) {
      Get.toNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2,
        onTap: _handleNavTap,
      ),
      body: RefreshIndicator(
        color: _primaryRed,
        onRefresh: _controller.loadWallet,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            Responsive.w(18),
            Responsive.h(10),
            Responsive.w(18),
            Responsive.h(24),
          ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                Row(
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
                        'My Wallet',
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

                SizedBox(height: Responsive.h(12)),

                // 2. Red Available Balance Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Responsive.w(22)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE30613), Color(0xFFC4000C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(Responsive.r(22)),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryRed.withValues(alpha: 0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: Responsive.w(54),
                          ),
                          SizedBox(width: Responsive.w(18)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Available Balance',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15.5),
                                    color: const Color(0xFFFFE5E7),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Obx(
                                  () => Text(
                                    _controller.formattedBalance,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(34),
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(18)),
                      ElevatedButton(
                        onPressed: () => _showAddMoneySheet(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _primaryRed,
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Add Money +',
                          style: TextStyle(
                            fontSize: Responsive.sp(15.5),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: Responsive.h(22)),

                // 3. 4 Circular Quick Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _walletAction(
                      icon: Icons.swap_horiz_rounded,
                      bg: const Color(0xFFE3F2FD),
                      fg: const Color(0xFF1976D2),
                      label: 'Send Money',
                      onTap: () => Get.toNamed(AppRoutes.familyWallet),
                    ),
                    _walletAction(
                      icon: Icons.atm_rounded,
                      bg: const Color(0xFFFFEBEE),
                      fg: _primaryRed,
                      label: 'Withdraw',
                      onTap: () => Get.toNamed(AppRoutes.withdrawMoney),
                    ),
                    _walletAction(
                      icon: Icons.receipt_long_rounded,
                      bg: const Color(0xFFE0F7FA),
                      fg: const Color(0xFF00838F),
                      label: 'History',
                      onTap: () => Get.toNamed(AppRoutes.bills),
                    ),
                  ],
                ),

                SizedBox(height: Responsive.h(24)),

                // 4. Recent Transactions Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Transactions',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(18.5),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _showPaymentHistorySheet(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEFF0),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Gateway History',
                              style: TextStyle(
                                fontSize: Responsive.sp(12),
                                fontWeight: FontWeight.w700,
                                color: _primaryRed,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.bills),
                          child: Row(
                            children: [
                              Text(
                                'See All',
                                style: TextStyle(
                                  fontSize: Responsive.sp(14),
                                  fontWeight: FontWeight.w700,
                                  color: _primaryRed,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: _primaryRed,
                                size: Responsive.w(20),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: Responsive.h(12)),

                // 5. Transactions White Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Responsive.r(20)),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Obx(
                    () => ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _controller.transactions.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final tx = _controller.transactions[index];
                      final isCredit = tx['isCredit'] as bool;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          radius: 21,
                          backgroundColor: isCredit
                              ? const Color(0xFFE6F7EA)
                              : const Color(0xFFE3F2FD),
                          child: Icon(
                            isCredit
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: isCredit ? _green : const Color(0xFF1976D2),
                            size: 20,
                          ),
                        ),
                        title: Text(
                          tx['title'] as String,
                          style: TextStyle(
                            fontSize: Responsive.sp(15.5),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                        subtitle: Text(
                          tx['time'] as String,
                          style: TextStyle(
                            fontSize: Responsive.sp(12.5),
                            color: const Color(0xFF6B7B8C),
                          ),
                        ),
                        trailing: Text(
                          tx['amount'] as String,
                          style: TextStyle(
                            fontSize: Responsive.sp(16.5),
                            fontWeight: FontWeight.w900,
                            color: isCredit ? _green : _navy,
                          ),
                        ),
                      );
                    },
                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _walletAction({
    required IconData icon,
    required Color bg,
    required Color fg,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: bg,
                child: Icon(icon, color: fg, size: 25),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(11.5),
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddMoneySheet(BuildContext context) {
    final amountController = TextEditingController(text: '500');
    final presets = [100, 500, 1000, 2000];
    int selectedPreset = 500;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDE3EA),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Add Money to Wallet',
                    style: TextStyle(
                      fontSize: Responsive.sp(19),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Instant top-up via Razorpay (UPI, Cards, Netbanking)',
                    style: TextStyle(
                      fontSize: Responsive.sp(12.5),
                      color: const Color(0xFF6B7B8C),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      final parsed = int.tryParse(val.trim()) ?? 0;
                      setSheetState(() => selectedPreset = parsed);
                    },
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(
                        fontSize: Responsive.sp(18),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                      hintText: 'Enter amount',
                      filled: true,
                      fillColor: const Color(0xFFF6F8FB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE1E7EE)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE1E7EE)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: presets.map((amt) {
                      final selected = selectedPreset == amt;
                      return ChoiceChip(
                        label: Text('₹$amt'),
                        selected: selected,
                        selectedColor: _primaryRed.withValues(alpha: 0.14),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected ? _primaryRed : _navy,
                        ),
                        onSelected: (_) {
                          setSheetState(() {
                            selectedPreset = amt;
                            amountController.text = amt.toString();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        final amount =
                            double.tryParse(amountController.text.trim()) ?? 0;
                        Navigator.of(sheetCtx).pop();
                        _controller.addMoneyToWallet(amount);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Proceed to Pay',
                        style: TextStyle(
                          fontSize: Responsive.sp(15.5),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPaymentHistorySheet(BuildContext context) {
    _controller.loadPaymentHistory();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDE3EA),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Razorpay Payment History',
                    style: TextStyle(
                      fontSize: Responsive.sp(18.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Obx(() {
                      final items = _controller.paymentHistory;
                      if (items.isEmpty) {
                        return const Center(
                          child: Text(
                            'No Razorpay payments yet.',
                            style: TextStyle(color: Color(0xFF6B7B8C)),
                          ),
                        );
                      }
                      return ListView.separated(
                        controller: scrollCtrl,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, idx) {
                          final p = items[idx];
                          final amt = p['amount'] ?? 0;
                          final status =
                              (p['status'] ?? 'paid').toString().toUpperCase();
                          final purpose = (p['purpose'] ?? 'wallet_topup')
                              .toString()
                              .replaceAll('_', ' ');
                          final payId = (p['razorpayPaymentId'] ??
                                  p['paymentId'] ??
                                  p['orderId'] ??
                                  '')
                              .toString();
                          final isPaid = status == 'PAID' ||
                              status == 'CAPTURED' ||
                              status == 'VERIFIED';
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 4),
                            leading: CircleAvatar(
                              backgroundColor: isPaid
                                  ? const Color(0xFFE6F7EA)
                                  : const Color(0xFFFFF3E0),
                              child: Icon(
                                isPaid
                                    ? Icons.check_circle_rounded
                                    : Icons.receipt_rounded,
                                color: isPaid
                                    ? _green
                                    : const Color(0xFFF57C00),
                              ),
                            ),
                            title: Text(
                              purpose.toUpperCase(),
                              style: TextStyle(
                                fontSize: Responsive.sp(13.5),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            subtitle: Text(
                              payId.isNotEmpty
                                  ? payId
                                  : (p['createdAt'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Responsive.sp(12),
                                color: const Color(0xFF6B7B8C),
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹$amt',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                                Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(10.5),
                                    fontWeight: FontWeight.w700,
                                    color: isPaid
                                        ? _green
                                        : const Color(0xFFF57C00),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
