import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/location_picker_sheet.dart';
import '../../routes/app_routes.dart';
import '../notifications/notifications_controller.dart';
import '../shopping_lists/shopping_list_controller.dart';
import 'home_controller.dart';

typedef HomeScreen = HomeView;

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF138808);
  int _bannerIndex = 0;
  late final PageController _bannerPageController;
  Timer? _bannerAutoTimer;

  HomeController get _controller => Get.isRegistered<HomeController>()
      ? Get.find<HomeController>()
      : Get.put(HomeController(), permanent: true);

  @override
  void initState() {
    super.initState();
    _bannerPageController = PageController();
    _bannerAutoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final count = _controller.homeBanners.length;
      if (count > 1 && _bannerPageController.hasClients) {
        final next = (_bannerIndex + 1) % count;
        _bannerPageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.popularDeals.isEmpty && !_controller.isLoading.value) {
        _controller.loadHomeData();
      }
    });
  }

  @override
  void dispose() {
    _bannerAutoTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  void _openLocationPicker() {
    showFlipkartLocationSheet(
      context: context,
      onLocationUpdated: _controller.loadHomeData,
    );
  }

  void _handleNavTap(int index) {
    if (index == 1) {
      Get.toNamed(AppRoutes.stores);
    } else if (index == 2) {
      Get.toNamed(AppRoutes.wallet);
    } else if (index == 3) {
      Get.toNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.28,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: _handleNavTap,
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          Responsive.horizontalPadding(context) + 2,
          Responsive.h(10),
          Responsive.horizontalPadding(context) + 2,
          0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  // 1. Top Header (Flipkart-Style GPS Location + Logo + Bell)
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _openLocationPicker,
                          borderRadius: BorderRadius.circular(10),
                          child: Obx(() {
                            final loc = _controller.locationService;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: _primaryRed,
                                  size: Responsive.w(22),
                                ),
                                SizedBox(width: Responsive.w(4)),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              loc.headerTitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(14.5),
                                                fontWeight: FontWeight.w800,
                                                color: _navy,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: _navy,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        loc.isDetecting.value
                                            ? 'Detecting location...'
                                            : loc.areaOrAddress.value,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(10.5),
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF5A6B7C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                      Image.asset(
                        'assets/images/app_logo.png',
                        height: Responsive.h(52),
                        fit: BoxFit.contain,
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  Get.toNamed(AppRoutes.barcodeScanner),
                              tooltip: 'Scan Barcode',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: Icon(
                                Icons.qr_code_scanner_rounded,
                                color: _navy,
                                size: Responsive.w(23),
                              ),
                            ),
                            Obx(() {
                              final unread =
                                  Get.isRegistered<NotificationsController>()
                                      ? Get.find<NotificationsController>()
                                          .unreadCount
                                          .value
                                      : 0;
                              return Stack(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        Get.toNamed(AppRoutes.notifications),
                                    tooltip: 'Notifications',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                    icon: Icon(
                                      Icons.notifications_none_rounded,
                                      color: _navy,
                                      size: Responsive.w(24),
                                    ),
                                  ),
                                  if (unread > 0)
                                    Positioned(
                                      right: 6,
                                      top: 6,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: _primaryRed,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: Responsive.h(14)),

                // 2. Search Bar (Tap -> Product Search Screen)
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.products),
                  child: Container(
                    height: Responsive.h(50),
                    padding: EdgeInsets.symmetric(horizontal: Responsive.w(14)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                      boxShadow: [
                        BoxShadow(
                          color: _navy.withValues(alpha: 0.07),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF6B7B8C),
                        ),
                        SizedBox(width: Responsive.w(10)),
                        Expanded(
                          child: Text(
                            'Search products or stores...',
                            style: TextStyle(
                              color: const Color(0xFF7A8B9C),
                              fontSize: Responsive.sp(14.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: Responsive.h(18)),

                // 3. Admin-Controlled Home Banners Carousel (only shown when API returns banners/ads)
                Obx(() {
                  final banners = _controller.homeBanners;
                  if (banners.isEmpty) {
                    if (_controller.promoTitle.value.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return _buildFallbackPromoBanner();
                  }
                  return Column(
                    children: [
                      SizedBox(
                        height: Responsive.h(148),
                        child: PageView.builder(
                          controller: _bannerPageController,
                          itemCount: banners.length,
                          onPageChanged: (index) {
                            setState(() => _bannerIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final banner = banners[index];
                            return _buildHomeBannerCard(banner);
                          },
                        ),
                      ),
                      if (banners.length > 1) ...[
                        SizedBox(height: Responsive.h(8)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(banners.length, (i) {
                            final active = i == _bannerIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 18 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? _primaryRed
                                    : _navy.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                      ],
                    ],
                  );
                }),

                SizedBox(height: Responsive.h(20)),

                // 4. 4 Quick Shortcut Icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _quickAction(
                      icon: Icons.storefront_rounded,
                      color: const Color(0xFF1565C0),
                      label: 'Nearby Stores',
                      onTap: () => Get.toNamed(AppRoutes.stores),
                    ),
                    _quickAction(
                      icon: Icons.grid_view_rounded,
                      color: const Color(0xFF7B1FA2),
                      label: 'Categories',
                      onTap: () => Get.toNamed(AppRoutes.categories),
                    ),
                    _quickAction(
                      icon: Icons.local_offer_rounded,
                      color: const Color(0xFFFF8F00),
                      label: 'Offers',
                      onTap: () => Get.toNamed(AppRoutes.affiliate),
                    ),
                    _quickAction(
                      icon: Icons.favorite_rounded,
                      color: _primaryRed,
                      label: 'Wishlist',
                      onTap: () => Get.toNamed(AppRoutes.wishlist),
                    ),
                  ],
                ),

                SizedBox(height: Responsive.h(22)),

                // 5. Popular Deals Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Popular Deals',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(19),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.products),
                      child: Row(
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(
                              fontSize: Responsive.sp(14),
                              fontWeight: FontWeight.w700,
                              color: _primaryRed,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: _primaryRed,
                            size: Responsive.w(20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: Responsive.h(12)),

                // 6. Deal Cards List (Only Popular Deals section scrolls)
                Expanded(
                  child: RefreshIndicator(
                    color: _primaryRed,
                    onRefresh: _controller.loadHomeData,
                    child: Obx(() {
                      if (_controller.isLoading.value &&
                          _controller.popularDeals.isEmpty) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(bottom: Responsive.h(20)),
                          children: const [AppLoadingSkeleton()],
                        );
                      }
                      if (_controller.popularDeals.isEmpty) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(bottom: Responsive.h(20)),
                          children: [
                            AppEmptyState(
                              icon: Icons.local_offer_outlined,
                              title: 'No Deals Available',
                              subtitle: 'Pull to refresh or check back soon.',
                              actionLabel: 'Refresh',
                              onAction: _controller.loadHomeData,
                            ),
                          ],
                        );
                      }
                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.only(bottom: Responsive.h(20)),
                        itemCount: _controller.popularDeals.length,
                        itemBuilder: (context, index) {
                          return _dealCard(_controller.popularDeals[index]);
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Container(
                width: Responsive.w(56),
                height: Responsive.w(56),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Responsive.r(16)),
                  boxShadow: [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.07),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: Responsive.w(28)),
              ),
              SizedBox(height: Responsive.h(7)),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(11.5),
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dealCard(Map<String, dynamic> deal) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: deal),
      child: Container(
        margin: EdgeInsets.only(bottom: Responsive.h(12)),
      padding: EdgeInsets.all(Responsive.w(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.r(16)),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: Responsive.w(62),
            height: Responsive.w(62),
            decoration: BoxDecoration(
              color: (deal['color'] as Color).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Responsive.r(12)),
            ),
            child: AppNetworkImage(
              imageUrl: deal['imageUrl']?.toString(),
              fallbackIcon: deal['icon'] as IconData,
              fallbackColor: deal['color'] as Color,
              iconSize: Responsive.w(32),
              borderRadius: BorderRadius.circular(Responsive.r(12)),
            ),
          ),
          SizedBox(width: Responsive.w(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deal['name'] as String,
                  style: TextStyle(
                    fontSize: Responsive.sp(15.5),
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
                SizedBox(height: Responsive.h(6)),
                Row(
                  children: [
                    Text(
                      deal['price'] as String,
                      style: TextStyle(
                        fontSize: Responsive.sp(17),
                        fontWeight: FontWeight.w900,
                        color: _navy,
                      ),
                    ),
                    SizedBox(width: Responsive.w(8)),
                    Flexible(
                      child: Text(
                        deal['mrp'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(13.5),
                          color: const Color(0xFF8C9AA8),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(10),
                  vertical: Responsive.h(4),
                ),
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(Responsive.r(8)),
                ),
                child: Text(
                  deal['off'] as String,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: Responsive.sp(11.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: Responsive.h(8)),
              OutlinedButton(
                onPressed: () {
                  final name = (deal['name'] ?? '').toString();
                  final listCtrl = Get.isRegistered<ShoppingListController>()
                      ? Get.find<ShoppingListController>()
                      : Get.put(ShoppingListController());
                  listCtrl.addItem(name);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$name added to shopping list!'),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: 'View',
                        onPressed: () => Get.toNamed(AppRoutes.shoppingLists),
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryRed,
                  side: const BorderSide(color: _primaryRed, width: 1.3),
                  minimumSize: const Size(70, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '+ Add',
                  style: TextStyle(
                    fontSize: Responsive.sp(12.5),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildHomeBannerCard(Map<String, dynamic> banner) {
    final title = (banner['title'] ?? '').toString();
    final subtitle = (banner['subtitle'] ?? '').toString();
    final imageUrl = (banner['imageUrl'] ?? '').toString();
    final badgeText = (banner['badgeText'] ?? '').toString();
    final hasImage = imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: () => _controller.onBannerTap(banner),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFE30613),
              Color(0xFFFF6D00),
              Color(0xFFFF9800),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(Responsive.r(18)),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Responsive.r(18)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasImage)
                AppNetworkImage(
                  imageUrl: imageUrl,
                  fallbackIcon: Icons.campaign_rounded,
                  fallbackColor: const Color(0xFFFFE082),
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(Responsive.r(18)),
                ),
              if (hasImage)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.65),
                        Colors.black.withValues(alpha: 0.2),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(Responsive.w(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (badgeText.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(10.5),
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      SizedBox(height: Responsive.h(6)),
                    ],
                    if (title.isNotEmpty)
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(18),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: Responsive.h(5)),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(12.5),
                          color: const Color(0xFFFFF3E0),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackPromoBanner() {
    return GestureDetector(
      onTap: () {
        _controller.trackPromoClick();
        Get.toNamed(AppRoutes.affiliate);
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Responsive.w(18)),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFE30613),
              Color(0xFFFF6D00),
              Color(0xFFFF9800),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(Responsive.r(18)),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _controller.promoTitle.value.isNotEmpty
                          ? _controller.promoTitle.value
                          : 'Featured Offers',
                      style: TextStyle(
                        fontSize: Responsive.sp(20),
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: Responsive.h(6)),
                    Text(
                      _controller.promoSubtitle.value.isNotEmpty
                          ? _controller.promoSubtitle.value
                          : 'Explore latest deals near you',
                      style: TextStyle(
                        fontSize: Responsive.sp(13.5),
                        color: const Color(0xFFFFF3E0),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Obx(
              () => Container(
                width: Responsive.w(68),
                height: Responsive.w(68),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(Responsive.r(16)),
                ),
                child: AppNetworkImage(
                  imageUrl: _controller.promoImageUrl.value,
                  fallbackIcon: Icons.card_giftcard_rounded,
                  fallbackColor: const Color(0xFFFFE082),
                  iconSize: Responsive.w(40),
                  borderRadius: BorderRadius.circular(Responsive.r(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
