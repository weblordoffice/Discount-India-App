// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/location_service.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_store_map.dart';

class DeliveryTrackingScreen extends StatelessWidget {
  final int currentStep; // 0 = Placed, 1 = Preparing, 2 = Out for Delivery, 3 = Delivered

  const DeliveryTrackingScreen({super.key, this.currentStep = 2});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Order\nPlaced',
      'Preparing',
      'Out for\nDelivery',
      'Delivered',
    ];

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
                    'Delivery Tracking',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(20),
                8,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. 4-Step Progress Stepper
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(steps.length, (i) {
                          final isDone = i < currentStep;
                          final isActive = i == currentStep;
                          return Expanded(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 3,
                                        color: i == 0
                                            ? Colors.transparent
                                            : (isDone || isActive)
                                                ? (isActive
                                                    ? _primaryRed
                                                    : _green)
                                                : const Color(0xFFD5DEE7),
                                      ),
                                    ),
                                    Container(
                                      width: isActive ? 42 : 32,
                                      height: isActive ? 42 : 32,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isDone
                                            ? _green
                                            : isActive
                                                ? _primaryRed
                                                : const Color(0xFFDCE3EA),
                                      ),
                                      child: Icon(
                                        isActive
                                            ? Icons.delivery_dining_rounded
                                            : Icons.check_rounded,
                                        color: (isDone || isActive)
                                            ? Colors.white
                                            : const Color(0xFF9AA8B6),
                                        size: isActive ? 22 : 18,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 3,
                                        color: i == steps.length - 1
                                            ? Colors.transparent
                                            : isDone
                                                ? _green
                                                : const Color(0xFFD5DEE7),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  steps[i],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12),
                                    fontWeight: (isDone || isActive)
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: (isDone || isActive)
                                        ? _navy
                                        : const Color(0xFF8C9AA8),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 3. Scooter Delivery Hero Banner
                      Container(
                        width: Responsive.w(112),
                        height: Responsive.w(112),
                        decoration: BoxDecoration(
                          color: _primaryRed.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delivery_dining_rounded,
                          color: _primaryRed,
                          size: Responsive.w(64),
                        ),
                      ),
                      SizedBox(height: Responsive.h(14)),
                      Text(
                        'Your order is on the way!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(21),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: Responsive.sp(16),
                            color: _navy,
                          ),
                          children: const [
                            TextSpan(text: 'Arriving in '),
                            TextSpan(
                              text: '20 min',
                              style: TextStyle(
                                color: _primaryRed,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(20)),

                      // 4. Live Location Route Map Card
                      Container(
                        height: Responsive.h(165),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.08),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Builder(
                                  builder: (context) {
                                    final loc =
                                        Get.isRegistered<LocationService>()
                                            ? Get.find<LocationService>()
                                            : null;
                                    final lat = loc?.latitude.value ?? 12.9716;
                                    final lng = loc?.longitude.value ?? 77.5946;
                                    return AppStoreMap(
                                      latitude: lat,
                                      longitude: lng,
                                      markers: {
                                        Marker(
                                          markerId: const MarkerId('customer'),
                                          position: LatLng(lat, lng),
                                          infoWindow: const InfoWindow(
                                            title: 'Delivery Location',
                                          ),
                                        ),
                                        Marker(
                                          markerId: const MarkerId('rider'),
                                          position: LatLng(
                                            lat + 0.005,
                                            lng - 0.004,
                                          ),
                                          infoWindow: const InfoWindow(
                                            title: 'Delivery Partner',
                                            snippet: 'Arriving in 20 min',
                                          ),
                                        ),
                                      },
                                      fallbackBuilder: CustomPaint(
                                        painter: _DeliveryRouteMapPainter(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'Live Location',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12),
                                      fontWeight: FontWeight.w700,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                              ),
                              const Positioned(
                                top: 26,
                                right: 26,
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: _primaryRed,
                                  size: 36,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 5. Delivery Partner & Tracking ID Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.07),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Color(0xFFFFEBEE),
                                  child: Icon(
                                    Icons.person_rounded,
                                    color: _primaryRed,
                                    size: 28,
                                  ),
                                ),
                                SizedBox(width: Responsive.w(14)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Delivery Partner',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13),
                                          color: const Color(0xFF6B7B8C),
                                        ),
                                      ),
                                      Text(
                                        'Rohit Kumar',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(16.5),
                                          fontWeight: FontWeight.w800,
                                          color: _navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {
                                    final uri = Uri.parse('tel:+919876543210');
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFD0D7DE),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.phone_outlined,
                                      color: _navy,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFEBEE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.local_shipping_outlined,
                                    color: _primaryRed,
                                    size: 22,
                                  ),
                                ),
                                SizedBox(width: Responsive.w(14)),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tracking ID',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(13),
                                        color: const Color(0xFF6B7B8C),
                                      ),
                                    ),
                                    Text(
                                      '#DLV123456',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                  ],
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
          ),
        ],
      ),
    );
  }
}

class _DeliveryRouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF3EFE8),
    );

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6;
    for (double y = 25; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 20), roadPaint);
    }
    for (double x = 35; x < size.width; x += 55) {
      canvas.drawLine(Offset(x, 0), Offset(x - 30, size.height), roadPaint);
    }

    final route = Path()
      ..moveTo(28, size.height - 30)
      ..lineTo(size.width * 0.42, size.height - 52)
      ..lineTo(size.width * 0.58, size.height - 34)
      ..lineTo(size.width * 0.68, 52)
      ..lineTo(size.width - 42, 60);

    canvas.drawPath(
      route,
      Paint()
        ..color = const Color(0xFFE30613)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(28, size.height - 30),
      7,
      Paint()..color = const Color(0xFFE30613),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
