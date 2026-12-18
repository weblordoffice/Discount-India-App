// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../utils/responsive.dart';

/// Persistent 5-tab bottom navigation bar shared across Merchant screens.
class MerchantBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const MerchantBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _navy = Color(0xFF0A2240);

  /// Shared tab navigation for Merchant screens.
  static void navigateToTab(int index, {required int currentIndex}) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        Get.offAllNamed(AppRoutes.merchantDashboard);
      case 1:
        Get.toNamed(AppRoutes.deliveryOrders);
      case 2:
        Get.toNamed(AppRoutes.merchantAnalytics);
      case 3:
        Get.toNamed(AppRoutes.settlementLedger);
      case 4:
        Get.toNamed(AppRoutes.merchantProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = const [
      (icon: Icons.home_rounded, outline: Icons.home_outlined, label: 'Home'),
      (
        icon: Icons.assignment_rounded,
        outline: Icons.assignment_outlined,
        label: 'Orders',
      ),
      (
        icon: Icons.bar_chart_rounded,
        outline: Icons.insert_chart_outlined_rounded,
        label: 'Analytics',
      ),
      (
        icon: Icons.account_balance_wallet_rounded,
        outline: Icons.account_balance_wallet_outlined,
        label: 'Wallet',
      ),
      (
        icon: Icons.person_rounded,
        outline: Icons.person_outline_rounded,
        label: 'Profile',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = index == currentIndex;
              final item = items[index];
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (onTap != null) {
                      onTap!(index);
                    } else {
                      navigateToTab(index, currentIndex: currentIndex);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        width: isSelected ? Responsive.w(30) : 0,
                        margin: const EdgeInsets.only(bottom: 5),
                        decoration: BoxDecoration(
                          color: _primaryRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Icon(
                        isSelected ? item.icon : item.outline,
                        color: isSelected
                            ? _primaryRed
                            : const Color(0xFF6B7B8C),
                        size: Responsive.sp(22),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(10.5),
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? _primaryRed
                              : const Color(0xFF6B7B8C),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
