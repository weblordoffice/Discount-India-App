// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../routes/app_routes.dart';
import 'nearby_stores_view.dart';

class StoreDetailScreen extends StatefulWidget {
  final StoreModel? store;

  const StoreDetailScreen({super.key, this.store});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  bool _isFav = true;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF138808);

  StoreModel get _store =>
      widget.store ??
      (Get.arguments is StoreModel
          ? Get.arguments as StoreModel
          : const StoreModel(
              id: '',
              name: 'Store Details',
              distance: '',
              rating: 0,
              reviews: '',
              discount: '',
              address: '',
              hours: '',
            ));

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 1) {
      Get.back<void>();
    } else if (idx == 2) {
      Get.toNamed(AppRoutes.wallet);
    } else if (idx == 3) {
      Get.toNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      useSafeArea: false,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: _handleNavTap,
      ),
      body: Stack(
        children: [
          // 1. Top Store Banner Photo Area
          Container(
            height: Responsive.h(250),
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: store.imageUrl.trim().startsWith('http')
                ? AppNetworkImage(
                    imageUrl: store.imageUrl,
                    fallbackIcon: Icons.storefront_rounded,
                    fallbackColor: Colors.white,
                    iconSize: Responsive.w(62),
                    width: double.infinity,
                    height: Responsive.h(250),
                    fit: BoxFit.cover,
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.storefront_rounded,
                        size: Responsive.w(62),
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        store.name.split(' ').first,
                        style: TextStyle(
                          fontSize: Responsive.sp(32),
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
          ),

          // 2. Top Back & Favorite Buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleBtn(
                    icon: Icons.arrow_back_rounded,
                    color: _navy,
                    onTap: () => Get.back<void>(),
                  ),
                  _circleBtn(
                    icon: _isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _primaryRed,
                    onTap: () => setState(() => _isFav = !_isFav),
                  ),
                ],
              ),
            ),
          ),

          // 3. White Rounded Details Sheet
          Container(
            margin: EdgeInsets.only(top: Responsive.h(220)),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Responsive.r(26)),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(22),
                Responsive.h(24),
                Responsive.w(22),
                Responsive.h(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: TextStyle(
                      fontSize: Responsive.sp(23),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Rating & Distance
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB300),
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${store.rating}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: Responsive.sp(15),
                          color: _navy,
                        ),
                      ),
                      Text(
                        ' (${store.reviews})',
                        style: TextStyle(
                          color: const Color(0xFF6B7B8C),
                          fontSize: Responsive.sp(14),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          '|',
                          style: TextStyle(color: Color(0xFFD0D7DE)),
                        ),
                      ),
                      const Icon(
                        Icons.location_on_rounded,
                        color: _primaryRed,
                        size: 18,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        store.distance,
                        style: TextStyle(
                          fontSize: Responsive.sp(14.5),
                          fontWeight: FontWeight.w600,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Address & Timings
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: _primaryRed,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          store.address,
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        color: _navy,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        store.hours,
                        style: TextStyle(
                          fontSize: Responsive.sp(14.5),
                          color: _navy,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Green Offer Highlight Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF8EC),
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                      border: Border.all(color: const Color(0xFFB7E4BF)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: _green,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              store.discount,
                              style: TextStyle(
                                fontSize: Responsive.sp(20),
                                fontWeight: FontWeight.w900,
                                color: _green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'on selected products',
                          style: TextStyle(
                            fontSize: Responsive.sp(13.5),
                            color: const Color(0xFF2E5E31),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Red CTA Button -> Store QR / Check-in
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.h(54),
                    child: ElevatedButton(
                      onPressed: () => Get.toNamed(
                        AppRoutes.storeQr,
                        arguments: {
                          'storeId': store.id,
                          'storeName': store.name,
                        },
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _primaryRed.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Responsive.r(13)),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View Store QR / Check-in',
                            style: TextStyle(
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.qr_code_2_rounded, size: 21),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Store Highlights Chips
                  Text(
                    'Store Highlights',
                    style: TextStyle(
                      fontSize: Responsive.sp(16.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _highlightChip(
                        Icons.eco_rounded,
                        'Fresh Produce',
                        _primaryRed,
                      ),
                      _highlightChip(
                        Icons.local_offer_rounded,
                        'Daily Deals',
                        const Color(0xFFFF8C00),
                      ),
                      _highlightChip(
                        Icons.shopping_cart_rounded,
                        'Wide Range',
                        const Color(0xFFEF6C00),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  Widget _highlightChip(IconData icon, String label, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF3D5A5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: Responsive.sp(13),
              fontWeight: FontWeight.w600,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }
}
