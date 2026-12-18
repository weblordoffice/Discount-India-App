// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/responsive.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _navy = Color(0xFF0A2240);

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_rounded, outline: Icons.home_outlined, label: 'Home'),
      (
        icon: Icons.storefront_rounded,
        outline: Icons.storefront_outlined,
        label: 'Stores',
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
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 3,
                        width: isSelected ? Responsive.w(36) : 0,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: _primaryRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Icon(
                        isSelected ? item.icon : item.outline,
                        color:
                            isSelected ? _primaryRed : const Color(0xFF6B7B8C),
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(11.5),
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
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
