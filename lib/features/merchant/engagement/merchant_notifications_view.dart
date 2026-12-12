import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';

/// Screen 21 (Merchant): In-App Notifications (Green & Gradient Green Theme).
class MerchantNotificationsView extends StatefulWidget {
  const MerchantNotificationsView({super.key});

  @override
  State<MerchantNotificationsView> createState() =>
      _MerchantNotificationsViewState();
}

class _MerchantNotificationsViewState extends State<MerchantNotificationsView> {
  String _filter = 'All';

  static const _items = [
    (
      'Diwali Special Offer!',
      'Get 70% OFF on top brands!',
      '2h ago',
      'Offers',
      Icons.percent_rounded,
      AppColors.merchantGreen,
    ),
    (
      'New Delivery Order',
      'Order #D1002 is on the way.',
      '3h ago',
      'Orders',
      Icons.local_shipping_rounded,
      AppColors.primary,
    ),
    (
      'Ad Campaign Active',
      'Your ad is live for 7 days.',
      '5h ago',
      'System',
      Icons.campaign_rounded,
      AppColors.merchantGreen,
    ),
    (
      'Settlement Credited',
      '₹12,560 added to your wallet.',
      '1d ago',
      'System',
      Icons.account_balance_wallet_rounded,
      Color(0xFFD97706),
    ),
    (
      'Customer Review',
      'Nice store! ★★★★★',
      '1d ago',
      'Orders',
      Icons.star_rounded,
      Color(0xFF7C3AED),
    ),
    (
      'Festival Deal',
      'Flat 50% OFF for merchants!',
      '2d ago',
      'Offers',
      Icons.card_giftcard_rounded,
      AppColors.merchantGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    const tabs = ['All', 'Offers', 'Orders', 'System'];
    final visible = _filter == 'All'
        ? _items
        : _items.where((e) => e.$4 == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.horizontalPadding,
                  vertical: 8,
                ),
                child: Row(
                  children: tabs.map((t) {
                    final selected = t == _filter;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () => setState(() => _filter = t),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.merchantGreen
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? AppColors.merchantGreen
                                    : AppColors.border,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                t,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: r.h(6)),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.horizontalPadding,
                    vertical: 4,
                  ),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: item.$6.withValues(alpha: 0.14),
                            child: Icon(item.$5, color: item.$6, size: 21),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$1,
                                  style: TextStyle(
                                    fontSize: r.sp(14),
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.$2,
                                  style: TextStyle(
                                    fontSize: r.sp(12.5),
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.$3,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: CustomButton(
                  label: 'Mark All as Read',
                  variant: CustomButtonVariant.outlined,
                  borderColor: AppColors.merchantGreen,
                  foregroundColor: AppColors.merchantGreen,
                  leadingIcon: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.merchantGreen,
                    size: 19,
                  ),
                  onPressed: () => CustomSnackbar.success(
                    'All notifications marked as read.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
