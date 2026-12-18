// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'merchant_ads_controller.dart';

/// Merchant ad campaigns performance list with impressions, clicks, and CTR.
class AdCampaignsScreen extends StatefulWidget {
  const AdCampaignsScreen({super.key});

  @override
  State<AdCampaignsScreen> createState() => _AdCampaignsScreenState();
}

class _AdCampaignsScreenState extends State<AdCampaignsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantAdsController _controller;
  final List<String> _tabs = const ['All', 'Active', 'Expired'];

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantAdsController>()
        ? Get.find<MerchantAdsController>()
        : Get.put(MerchantAdsController());
    _controller.loadCampaigns();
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
              Responsive.h(12),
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
                    'Ad Campaigns',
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
                  onPressed: () => Get.toNamed(AppRoutes.createAdCampaign),
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    color: _primaryRed,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          // 2. Filter Pills
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            child: Obx(
              () => Row(
                children: _tabs.map((tab) {
                  final isSelected = tab == _controller.selectedTab.value;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _controller.selectedTab.value = tab,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: Responsive.h(42),
                        margin: EdgeInsets.symmetric(
                          horizontal: Responsive.w(4),
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? _primaryRed : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isSelected
                                ? _primaryRed
                                : const Color(0xFFD5DEE7),
                          ),
                        ),
                        child: Text(
                          tab,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(14),
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.white : _navy,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Campaign Analytics Cards
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadCampaigns,
              child: Obx(() {
                if (_controller.isLoading.value &&
                    _controller.campaigns.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: const [AppLoadingSkeleton(itemCount: 3)],
                  );
                }

                final filtered = _controller.filteredCampaigns;
                if (filtered.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: [
                      SizedBox(height: Responsive.h(60)),
                      AppEmptyState(
                        icon: Icons.campaign_outlined,
                        title: _controller.errorMessage.value.isNotEmpty
                            ? _controller.errorMessage.value
                            : 'No ${_controller.selectedTab.value.toLowerCase()} campaigns',
                        subtitle:
                            'Create a campaign to promote your store offers',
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
                    Responsive.h(20),
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final c = filtered[index];
                    final status = (c['status'] ?? 'Active').toString();
                    final isActive = status.toLowerCase() == 'active';
                    final title = (c['title'] ?? 'Store Offer').toString();
                    final offer =
                        (c['offer'] ?? c['description'] ?? '').toString();
                    final impressions =
                        (c['impressions'] ?? c['views'] ?? '0').toString();
                    final clicks = (c['clicks'] ?? '0').toString();
                    final ctr = (c['ctr'] ?? '0.0%').toString();

                    return Container(
                      margin: EdgeInsets.only(bottom: Responsive.h(16)),
                      padding: EdgeInsets.all(Responsive.w(16)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.07),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: Responsive.w(66),
                                height: Responsive.h(58),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFF4A148C)
                                      : const Color(0xFFF57C00),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isActive
                                      ? Icons.celebration_rounded
                                      : Icons.local_offer_rounded,
                                  color: Colors.white,
                                  size: Responsive.sp(30),
                                ),
                              ),
                              SizedBox(width: Responsive.w(14)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(17),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(2)),
                                    Text(
                                      offer,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(15),
                                        fontWeight: FontWeight.w700,
                                        color: _navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: Responsive.w(8)),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(12),
                                  vertical: Responsive.h(5),
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFFE6F7EA)
                                      : const Color(0xFFECEFF1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12.5),
                                    fontWeight: FontWeight.w800,
                                    color: isActive
                                        ? _green
                                        : const Color(0xFF546E7A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              _metricCol(impressions, 'Impressions'),
                              _verticalDivider(),
                              _metricCol(clicks, 'Clicks'),
                              _verticalDivider(),
                              _metricCol(ctr, 'CTR'),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ),

          // 4. Bottom View Analytics CTA
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(20),
              ),
              child: SizedBox(
                width: double.infinity,
                height: Responsive.h(54),
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.merchantAnalytics),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shadowColor: _primaryRed.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                    ),
                  ),
                  icon: Icon(Icons.bar_chart_rounded, size: Responsive.sp(22)),
                  label: Text(
                    'View Analytics',
                    style: TextStyle(
                      fontSize: Responsive.sp(17),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCol(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: Responsive.sp(18),
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
          SizedBox(height: Responsive.h(2)),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: Responsive.sp(12),
              color: const Color(0xFF5A6B7C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 34, color: const Color(0xFFE3E8EE));
  }
}
