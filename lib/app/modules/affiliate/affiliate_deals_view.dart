// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'affiliate_controller.dart';

class AffiliateDealsScreen extends StatelessWidget {
  const AffiliateDealsScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AffiliateController>()
        ? Get.find<AffiliateController>()
        : Get.put(AffiliateController());

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(10),
            ),
            child: Row(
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
                    'Affiliate Deals',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Festival Offers',
                  onPressed: () => Get.toNamed(AppRoutes.festivalOffers),
                  icon: Icon(
                    Icons.celebration_rounded,
                    color: _navy,
                    size: Responsive.w(24),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadDeals,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(18),
                  4,
                  Responsive.w(18),
                  Responsive.h(28),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      children: [
                        // 2. Hero Red Amazon Banner
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(Responsive.w(18)),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE50914), Color(0xFFB8000A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius:
                                BorderRadius.circular(Responsive.r(20)),
                            boxShadow: [
                              BoxShadow(
                                color: _primaryRed.withValues(alpha: 0.28),
                                blurRadius: 16,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Get Extra 10% OFF\non Amazon',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(20),
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(14)),
                                    ElevatedButton(
                                      onPressed: () async {
                                        final uri = Uri.parse(
                                          'https://www.amazon.in',
                                        );
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(
                                            uri,
                                            mode: LaunchMode.externalApplication,
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: _primaryRed,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(22),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'Shop Now',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: Responsive.sp(13.5),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD600),
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(14)),
                                ),
                                child: Text(
                                  '10%\nOFF',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _navy,
                                    fontWeight: FontWeight.w900,
                                    fontSize: Responsive.sp(16),
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(18)),

                        // 3. Partner Deal Cards
                        Obx(() {
                          if (controller.isLoadingDeals.value &&
                              controller.partners.isEmpty) {
                            return const AppLoadingSkeleton(itemCount: 3);
                          }
                          if (controller.partners.isEmpty) {
                            return const AppEmptyState(
                              icon: Icons.local_offer_outlined,
                              title: 'No affiliate deals available',
                              subtitle: 'Pull down to refresh',
                            );
                          }
                          return Column(
                            children: controller.partners.map((p) {
                              return Container(
                                margin:
                                    EdgeInsets.only(bottom: Responsive.h(14)),
                                padding: EdgeInsets.all(Responsive.w(14)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(18)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _navy.withValues(alpha: 0.06),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: Responsive.w(60),
                                      height: Responsive.w(60),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: (p['color'] as Color)
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(
                                          Responsive.r(14),
                                        ),
                                      ),
                                      child: (p['imageUrl']
                                                  ?.toString()
                                                  .startsWith('http') ??
                                              false)
                                          ? AppNetworkImage(
                                              imageUrl:
                                                  p['imageUrl']?.toString(),
                                              fallbackIcon:
                                                  Icons.local_offer_rounded,
                                              fallbackColor:
                                                  p['color'] as Color,
                                              width: Responsive.w(60),
                                              height: Responsive.w(60),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                Responsive.r(14),
                                              ),
                                            )
                                          : Text(
                                              p['badge'] as String,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(26),
                                                fontWeight: FontWeight.w900,
                                                color: p['color'] as Color,
                                              ),
                                            ),
                                    ),
                                    SizedBox(width: Responsive.w(14)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p['name'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(16),
                                              fontWeight: FontWeight.w800,
                                              color: _navy,
                                            ),
                                          ),
                                          Text(
                                            p['offer'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(15),
                                              fontWeight: FontWeight.w800,
                                              color: _navy,
                                            ),
                                          ),
                                          Text(
                                            p['sub'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(13),
                                              color: const Color(0xFF5A6B7C),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            p['valid'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(11.5),
                                              color: const Color(0xFF7A8B9C),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFE5E7),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            p['earn'] as String,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(12.5),
                                              fontWeight: FontWeight.w800,
                                              color: _primaryRed,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          height: 34,
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              final rawUrl =
                                                  (p['url'] ?? '').toString();
                                              final name = (p['name'] ?? '')
                                                  .toString()
                                                  .toLowerCase()
                                                  .replaceAll(' ', '');
                                              final target = rawUrl
                                                      .startsWith('http')
                                                  ? rawUrl
                                                  : 'https://www.$name.com';
                                              final uri = Uri.parse(target);
                                              if (await canLaunchUrl(uri)) {
                                                await launchUrl(
                                                  uri,
                                                  mode: LaunchMode
                                                      .externalApplication,
                                                );
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _primaryRed,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            child: Text(
                                              'Shop Now',
                                              style: TextStyle(
                                                fontSize: Responsive.sp(12.5),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        }),
                      ],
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
}
