import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';

/// Screen 23 (Merchant): Help & Support (Green & Gradient Green Theme).
class MerchantHelpSupportView extends StatelessWidget {
  const MerchantHelpSupportView({super.key});

  static const _options = [
    (
      'FAQs',
      'Find answers to common questions',
      Icons.help_outline_rounded,
      AppColors.primary,
    ),
    (
      'Contact Us',
      'Call, Email or Chat',
      Icons.call_outlined,
      AppColors.merchantGreen,
    ),
    (
      'Raise a Ticket',
      'Get support from our team',
      Icons.confirmation_number_outlined,
      Color(0xFFEA580C),
    ),
    (
      'Terms & Conditions',
      'Read our terms',
      Icons.description_outlined,
      Color(0xFF2563EB),
    ),
    (
      'Privacy Policy',
      'Your privacy is our priority',
      Icons.privacy_tip_outlined,
      Color(0xFF0284C7),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => CustomSnackbar.info('Live chat is online.'),
            icon: const Icon(Icons.headset_mic_outlined),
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
                // Soft Green Gradient Support Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.merchantCardStart,
                        AppColors.merchantCardEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.merchantBorder.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent_rounded,
                          color: AppColors.merchantGreen,
                          size: 38,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "We're Here to Help!",
                              style: TextStyle(
                                fontSize: r.sp(17),
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Get quick support for\nany issue.',
                              style: TextStyle(
                                fontSize: r.sp(13),
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(18)),

                ..._options.map((opt) {
                  final (title, sub, icon, color) = opt;
                  return Padding(
                    padding: EdgeInsets.only(bottom: r.h(10)),
                    child: InkWell(
                      onTap: () => CustomSnackbar.info('Opening $title...'),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: color.withValues(alpha: 0.12),
                              child: Icon(icon, color: color, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: r.sp(14.5),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    sub,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                SizedBox(height: r.h(10)),

                // Customer Care Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.merchantCardStart,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.merchantBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.headset_mic_rounded,
                        color: AppColors.merchantGreen,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Customer Care',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '+91 98765 43210',
                            style: TextStyle(
                              fontSize: r.sp(16),
                              fontWeight: FontWeight.w800,
                              color: AppColors.merchantGreen,
                            ),
                          ),
                          const Text(
                            '(Mon – Sat, 9 AM – 9 PM)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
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
