import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../auth/merchant_login_view.dart';
import '../merchant_controller.dart';

/// Screen 18: Ad List + Click Analytics (Blue Theme).
class MerchantCampaignsView extends GetView<MerchantController> {
  const MerchantCampaignsView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    const filters = ['All', 'Active', 'Expired'];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Ad Campaigns',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.merchantCreateCampaign),
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Create Campaign',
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
                child: Obx(() {
                  final active = controller.campaignFilter.value;
                  return Row(
                    children: filters.map((f) {
                      final selected = f == active;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            onTap: () => controller.campaignFilter.value = f,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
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
                                  f,
                                  style: TextStyle(
                                    fontSize: 13,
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
                  );
                }),
              ),
              SizedBox(height: r.h(8)),

              Expanded(
                child: Obx(() {
                  final items = controller.filteredCampaigns;
                  return ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.horizontalPadding,
                      vertical: 4,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => SizedBox(height: r.h(14)),
                    itemBuilder: (context, index) {
                      final ad = items[index];
                      final isActive = ad.status == 'Active';
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 68,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: ad.gradientColors,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.campaign_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ad.title,
                                        style: TextStyle(
                                          fontSize: r.sp(15),
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ad.offerLine,
                                        style: TextStyle(
                                          fontSize: r.sp(13),
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? const Color(0xFFDCFCE7)
                                        : AppColors.surfaceSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    ad.status,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isActive
                                          ? AppColors.merchantGreen
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(color: AppColors.divider, height: 1),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _MetricCol(
                                  value: ad.impressions,
                                  label: 'Impressions',
                                ),
                                _MetricCol(value: ad.clicks, label: 'Clicks'),
                                _MetricCol(value: ad.ctr, label: 'CTR'),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),

              Padding(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: CustomButton(
                  label: 'View Analytics',
                  gradient: merchantGreenGradient,
                  leadingIcon: const Icon(
                    Icons.bar_chart_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => CustomSnackbar.info(
                    'All campaign click analytics are up to date.',
                    title: 'Campaign Analytics',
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

class _MetricCol extends StatelessWidget {
  const _MetricCol({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
