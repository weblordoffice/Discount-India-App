// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'merchant_wallet_controller.dart';

/// Merchant settlement ledger showing total sales, commission, and transactions.
class SettlementLedgerScreen extends StatefulWidget {
  const SettlementLedgerScreen({super.key});

  @override
  State<SettlementLedgerScreen> createState() => _SettlementLedgerScreenState();
}

class _SettlementLedgerScreenState extends State<SettlementLedgerScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantWalletController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantWalletController>()
        ? Get.find<MerchantWalletController>()
        : Get.put(MerchantWalletController());
    _controller.loadWallet();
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
                    'Settlement Ledger',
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
                IconButton(
                  onPressed: () => Get.toNamed(AppRoutes.merchantWithdraw),
                  icon: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: _navy,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadWallet,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  Responsive.h(6),
                  horizontalPad,
                  Responsive.h(28),
                ),
                child: ResponsiveContainer(
                  child: Obx(() {
                    if (_controller.isLoading.value &&
                        _controller.transactions.isEmpty &&
                        _controller.totalSales.value == 0) {
                      return const AppLoadingSkeleton(itemCount: 3);
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Total Sales & Settlement Summary Card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(Responsive.w(20)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              Responsive.r(22),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _navy.withValues(alpha: 0.08),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Sales',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(15),
                                            color: const Color(0xFF5A6B7C),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: Responsive.h(4)),
                                        Text(
                                          '₹${_controller.formatMoney(_controller.totalSales.value)}',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(31),
                                            fontWeight: FontWeight.w900,
                                            color: _navy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  CircleAvatar(
                                    radius: Responsive.r(28),
                                    backgroundColor: const Color(0xFFE8F1FC),
                                    child: Icon(
                                      Icons.trending_up_rounded,
                                      color: const Color(0xFF1976D2),
                                      size: Responsive.sp(32),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 28),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Platform Commission (0.5%)',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(14.5),
                                        color: const Color(0xFF4A5D73),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${_controller.formatMoney(_controller.platformCommission.value)}',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(16.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Net Settlement',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16.5),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${_controller.formatMoney(_controller.netSettlement.value)}',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(18),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: Responsive.h(16)),
                              SizedBox(
                                width: double.infinity,
                                height: Responsive.h(48),
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      Get.toNamed(AppRoutes.merchantWithdraw),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryRed,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                    Icons.account_balance_wallet_rounded,
                                    size: Responsive.sp(18),
                                  ),
                                  label: Text(
                                    'Withdraw Money',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(22)),

                        Text(
                          'Transaction History',
                          style: TextStyle(
                            fontSize: Responsive.sp(19),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),

                        SizedBox(height: Responsive.h(12)),

                        // 3. Transaction History White Card
                        if (_controller.transactions.isEmpty)
                          AppEmptyState(
                            icon: Icons.account_balance_wallet_outlined,
                            title: _controller.errorMessage.value.isNotEmpty
                                ? _controller.errorMessage.value
                                : 'No settlement transactions yet',
                            subtitle: 'Pull down to refresh ledger',
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(20),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _navy.withValues(alpha: 0.07),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _controller.transactions.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final tx = _controller.transactions[index];
                                  final type =
                                      (tx['type'] ?? '').toString().toLowerCase();
                                  final isCredit =
                                      tx['isCredit'] == true ||
                                      type == 'credit' ||
                                      type == 'cashback' ||
                                      type == 'sale';
                                  final title =
                                      (tx['title'] ??
                                              tx['description'] ??
                                              (isCredit
                                                  ? 'Sales Credit'
                                                  : 'Debit'))
                                          .toString();
                                  final time =
                                      (tx['createdAt'] ?? tx['time'] ?? '')
                                          .toString();
                                  final rawAmt =
                                      (tx['amount'] ?? '0').toString();
                                  final prefix = isCredit ? '+' : '-';
                                  final amtDisplay = rawAmt.startsWith('+') ||
                                          rawAmt.startsWith('-')
                                      ? rawAmt
                                      : '$prefix₹$rawAmt';

                                  return ListTile(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: Responsive.w(16),
                                      vertical: Responsive.h(6),
                                    ),
                                    leading: CircleAvatar(
                                      radius: Responsive.r(21),
                                      backgroundColor: isCredit
                                          ? _green
                                          : _primaryRed,
                                      child: Icon(
                                        isCredit
                                            ? Icons.arrow_upward_rounded
                                            : Icons.arrow_downward_rounded,
                                        color: Colors.white,
                                        size: Responsive.sp(20),
                                      ),
                                    ),
                                    title: Text(
                                      title,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    subtitle: time.isNotEmpty
                                        ? Text(
                                            time,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(13),
                                              color: const Color(0xFF5A6B7C),
                                            ),
                                          )
                                        : null,
                                    trailing: Text(
                                      amtDisplay,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(17),
                                        fontWeight: FontWeight.w900,
                                        color: isCredit ? _green : _primaryRed,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
