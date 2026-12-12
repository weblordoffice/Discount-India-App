import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../auth/merchant_login_view.dart';

/// Screen 11: Merchant Store Profile / Timings (Blue Theme).
class MerchantStoreProfileView extends StatelessWidget {
  const MerchantStoreProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Store Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => CustomSnackbar.info(
              'Store edit mode ready.',
              title: 'Edit Store',
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Storefront Banner (Green gradient)
                Container(
                  height: r.h(170),
                  decoration: BoxDecoration(
                    gradient: merchantGreenGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.storefront_rounded,
                        size: r.w(100),
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          'FreshMart',
                          style: TextStyle(
                            fontSize: r.sp(24),
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(18)),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'FreshMart Supermarket',
                        style: TextStyle(
                          fontSize: r.sp(20),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.merchantGreen,
                      size: 20,
                    ),
                  ],
                ),
                SizedBox(height: r.h(6)),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.accentOrange,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '4.5 (1.2k reviews)',
                      style: TextStyle(
                        fontSize: r.sp(13.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(14)),

                _DetailRow(
                  icon: Icons.location_on_outlined,
                  text: '123 MG Road, Bengaluru,\nKarnataka - 560001',
                ),
                SizedBox(height: r.h(10)),
                const _DetailRow(
                  icon: Icons.phone_outlined,
                  text: '+91 98765 43210',
                ),
                SizedBox(height: r.h(18)),

                // Store Timings Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            color: AppColors.merchantGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Store Timings',
                            style: TextStyle(
                              fontSize: r.sp(15),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Open',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.merchantGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Mon – Sun',
                        style: TextStyle(
                          fontSize: r.sp(13.5),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '8:00 AM – 11:00 PM',
                        style: TextStyle(
                          fontSize: r.sp(14.5),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(24)),

                CustomButton(
                  label: 'Edit Profile',
                  gradient: merchantGreenGradient,
                  onPressed: () => CustomSnackbar.success(
                    'Store profile & timings saved.',
                    title: 'Profile Updated',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.merchantGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
