// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/services/location_service.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/app_store_map.dart';
import '../../routes/app_routes.dart';
import 'stores_controller.dart';

class StoreModel {
  final String id;
  final String name;
  final String distance;
  final double rating;
  final String reviews;
  final String discount;
  final String address;
  final String hours;
  final String imageUrl;

  const StoreModel({
    this.id = 'store_1',
    required this.name,
    required this.distance,
    required this.rating,
    required this.reviews,
    required this.discount,
    required this.address,
    required this.hours,
    this.imageUrl = '',
  });
}

class NearbyStoresScreen extends StatefulWidget {
  const NearbyStoresScreen({super.key});

  @override
  State<NearbyStoresScreen> createState() => _NearbyStoresScreenState();
}

class _NearbyStoresScreenState extends State<NearbyStoresScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF138808);

  StoresController get _controller => Get.isRegistered<StoresController>()
      ? Get.find<StoresController>()
      : Get.put(StoresController());

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 2) {
      Get.toNamed(AppRoutes.wallet);
    } else if (idx == 3) {
      Get.toNamed(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: _navy,
        centerTitle: true,
        title: Text(
          'Nearby Stores',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: Responsive.sp(19),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: Responsive.w(14)),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: Responsive.w(17),
                  color: _navy,
                ),
                const SizedBox(width: 3),
                Obx(
                  () => Text(
                    Get.isRegistered<LocationService>()
                        ? Get.find<LocationService>().city.value
                        : 'Bengaluru',
                    style: TextStyle(
                      fontSize: Responsive.sp(13),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: _handleNavTap,
      ),
      body: Column(
        children: [
          // 1. Stylized Map Section with Floating Search Bar & Pins
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Obx(() {
                    final loc = Get.isRegistered<LocationService>()
                        ? Get.find<LocationService>()
                        : null;
                    final lat = loc?.latitude.value ?? 12.9716;
                    final lng = loc?.longitude.value ?? 77.5946;
                    final stores = _controller.filteredStores;
                    final markers = List.generate(stores.length, (i) {
                      final store = stores[i];
                      final offset = (i + 1) * 0.004;
                      return Marker(
                        markerId: MarkerId(store.id),
                        position: LatLng(lat + offset, lng - offset / 2),
                        infoWindow: InfoWindow(
                          title: store.name,
                          snippet: '${store.distance} • ${store.discount}',
                        ),
                      );
                    }).toSet();

                    return AppStoreMap(
                      latitude: lat,
                      longitude: lng,
                      markers: markers,
                      fallbackBuilder: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _CityMapPlaceholderPainter(),
                            ),
                          ),
                          const Center(
                            child: CircleAvatar(
                              radius: 26,
                              backgroundColor: Color(0x331E88E5),
                              child: CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.white,
                                child: CircleAvatar(
                                  radius: 7,
                                  backgroundColor: Color(0xFF1E88E5),
                                ),
                              ),
                            ),
                          ),
                          Positioned(top: 95, left: 85, child: _mapPin()),
                          Positioned(top: 105, right: 70, child: _mapPin()),
                          Positioned(bottom: 65, left: 45, child: _mapPin()),
                          Positioned(bottom: 45, right: 40, child: _mapPin()),
                        ],
                      ),
                    );
                  }),
                ),

                // Floating Search Bar
                Positioned(
                  top: 14,
                  left: 16,
                  right: 16,
                  child: Container(
                    height: Responsive.h(48),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(Responsive.r(14)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (val) => _controller.searchQuery.value = val,
                      decoration: const InputDecoration(
                        hintText: 'Search nearby stores...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: Color(0xFF6B7B8C),
                        ),
                        suffixIcon: Icon(
                          Icons.tune_rounded,
                          color: Color(0xFF6B7B8C),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Bottom White Sheet with Nearby Store List
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Responsive.r(24)),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: Responsive.w(44),
                      height: 4,
                      margin: const EdgeInsets.only(top: 10, bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5DCE3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Responsive.w(18)),
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Nearby Stores (${_controller.filteredStores.length})',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                              ),
                              ...[5.0, 10.0, 25.0].map((km) {
                                final active =
                                    _controller.selectedRadiusKm.value == km;
                                return GestureDetector(
                                  onTap: () =>
                                      _controller.loadNearbyStores(radiusKm: km),
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? _primaryRed
                                          : const Color(0xFFF3F6F9),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${km.toInt()}km',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(11),
                                        fontWeight: FontWeight.w700,
                                        color: active ? Colors.white : _navy,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Stores offering active discounts near you',
                            style: TextStyle(
                              fontSize: Responsive.sp(13),
                              color: const Color(0xFF6B7B8C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Obx(() {
                      final filtered = _controller.filteredStores;
                      if (_controller.isLoading.value && filtered.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(18),
                          ),
                          child: const AppLoadingSkeleton(itemCount: 3),
                        );
                      }
                      if (filtered.isEmpty) {
                        return SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(18),
                          ),
                          child: AppEmptyState(
                            icon: Icons.storefront_outlined,
                            title: 'No matching stores found',
                            subtitle:
                                'Try increasing search radius or clearing filter.',
                            actionLabel: 'Reset Filter',
                            onAction: () {
                              _controller.searchQuery.value = '';
                              _controller.loadNearbyStores(radiusKm: 25);
                            },
                          ),
                        );
                      }
                      return RefreshIndicator(
                        color: _primaryRed,
                        onRefresh: _controller.loadNearbyStores,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(18),
                          ),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 18),
                          itemBuilder: (context, index) {
                            final store = filtered[index];
                        return InkWell(
                          onTap: () => Get.toNamed(
                            AppRoutes.storeDetail,
                            arguments: store,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: Responsive.w(68),
                                height: Responsive.h(58),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(12)),
                                ),
                                child: AppNetworkImage(
                                  imageUrl: store.imageUrl,
                                  fallbackIcon: Icons.storefront_rounded,
                                  fallbackColor: _green,
                                  iconSize: Responsive.w(30),
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(12)),
                                ),
                              ),
                              SizedBox(width: Responsive.w(14)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      store.name,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(15.5),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '${store.distance} • ',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(12.5),
                                            color: const Color(0xFF5A6B7C),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.star_rounded,
                                          color: Color(0xFFFFB300),
                                          size: 15,
                                        ),
                                        Expanded(
                                          child: Text(
                                            ' ${store.rating} (${store.reviews})',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(12.5),
                                              color: const Color(0xFF5A6B7C),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F5E9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        store.discount,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(11.5),
                                          fontWeight: FontWeight.w800,
                                          color: _green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: _navy,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapPin() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: _primaryRed,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: const Icon(Icons.local_mall_rounded, color: Colors.white, size: 16),
    );
  }
}

class _CityMapPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF3EFE8),
    );

    final parkPaint = Paint()..color = const Color(0xFFD8EED6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.65, size.height * 0.45, 90, 75),
        const Radius.circular(14),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.1, size.height * 0.6, 80, 65),
        const Radius.circular(14),
      ),
      parkPaint,
    );

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;

    for (double y = 30; y < size.height; y += 52) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 35), roadPaint);
    }
    for (double x = 25; x < size.width; x += 68) {
      canvas.drawLine(Offset(x, 0), Offset(x - 45, size.height), roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
