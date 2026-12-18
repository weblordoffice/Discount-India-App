// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';
import 'merchant_billing_controller.dart';

/// Merchant bill history list with search and date range filters.
class MerchantBillHistoryScreen extends StatefulWidget {
  const MerchantBillHistoryScreen({super.key});

  @override
  State<MerchantBillHistoryScreen> createState() =>
      _MerchantBillHistoryScreenState();
}

class _MerchantBillHistoryScreenState extends State<MerchantBillHistoryScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantBillingController _controller;

  static const List<String> _filters = [
    'All',
    'Today',
    'This Week',
    'This Month',
  ];

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantBillingController>()
        ? Get.find<MerchantBillingController>()
        : Get.put(MerchantBillingController());
    _controller.loadBills();
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 1),
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.sp(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Bill History',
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
                  onPressed: () => Get.toNamed(AppRoutes.createBill),
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: _primaryRed,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          // 2. Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            child: Container(
              height: Responsive.h(48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Responsive.r(14)),
                border: Border.all(color: const Color(0xFFD5DEE7)),
              ),
              child: TextField(
                onChanged: (v) => _controller.searchQuery.value = v,
                style: TextStyle(fontSize: Responsive.sp(14), color: _navy),
                decoration: InputDecoration(
                  hintText: 'Search by Bill No. or Customer...',
                  hintStyle: TextStyle(
                    color: const Color(0xFF7A8B9C),
                    fontSize: Responsive.sp(14),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5A6B7C),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: Responsive.h(13),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: Responsive.h(12)),

          // 3. Filter Chips
          SizedBox(
            height: Responsive.h(38),
            child: Obx(() {
              final selectedRange = _controller.selectedRange.value;
              final billsCount = _controller.bills.length;
              return ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => SizedBox(width: Responsive.w(8)),
                itemBuilder: (context, index) {
                  final f = _filters[index];
                  final isSelected = f == selectedRange;
                  final label = f == 'All' ? 'All ($billsCount)' : f;
                  return GestureDetector(
                    onTap: () => _controller.setHistoryRange(f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(16),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? _primaryRed : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? _primaryRed
                              : const Color(0xFFD5DEE7),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: Responsive.sp(13),
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : _navy,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          SizedBox(height: Responsive.h(14)),

          // 4. Bills List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadBills,
              child: Obx(() {
                if (_controller.isLoadingHistory.value &&
                    _controller.bills.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: const [AppLoadingSkeleton(itemCount: 4)],
                  );
                }

                final filtered = _controller.filteredBills;
                if (filtered.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: [
                      SizedBox(height: Responsive.h(60)),
                      const AppEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No bills found',
                        subtitle: 'Generated store bills will appear here',
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    0,
                    horizontalPad,
                    Responsive.h(24),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final bill = filtered[index];
                    final billNo =
                        (bill['billNumber'] ??
                                bill['billNo'] ??
                                bill['id'] ??
                                '#BIL')
                            .toString();
                    final rawAmount =
                        (bill['totalAmount'] ?? bill['amount'] ?? '0')
                            .toString();
                    final amountStr = rawAmount.startsWith('₹')
                        ? rawAmount
                        : '₹$rawAmount';
                    final customer =
                        (bill['customerName'] ??
                                bill['customerPhone'] ??
                                'Walk-in Customer')
                            .toString();
                    final dateStr =
                        (bill['createdAt'] ?? bill['date'] ?? '').toString();
                    final status = (bill['status'] ?? 'Paid').toString();

                    return InkWell(
                      onTap: () => Get.toNamed(
                        AppRoutes.digitalReceipt,
                        arguments: {'billNumber': billNo},
                      ),
                      borderRadius: BorderRadius.circular(Responsive.r(16)),
                      child: Container(
                        margin: EdgeInsets.only(bottom: Responsive.h(12)),
                        padding: EdgeInsets.all(Responsive.w(14)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(16)),
                          border: Border.all(color: const Color(0xFFE5ECF2)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: Responsive.r(21),
                              backgroundColor: const Color(0xFFEBF2FA),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                color: _navy,
                                size: Responsive.sp(20),
                              ),
                            ),
                            SizedBox(width: Responsive.w(12)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    billNo.startsWith('#') ? billNo : '#$billNo',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.h(2)),
                                  Text(
                                    dateStr.isNotEmpty
                                        ? '$customer • $dateStr'
                                        : customer,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12),
                                      color: const Color(0xFF6B7B8C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Text(
                              amountStr,
                              style: TextStyle(
                                fontSize: Responsive.sp(16.5),
                                fontWeight: FontWeight.w900,
                                color: _navy,
                              ),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(10),
                                vertical: Responsive.h(5),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F7EA),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: Responsive.sp(12),
                                  fontWeight: FontWeight.w800,
                                  color: _green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
