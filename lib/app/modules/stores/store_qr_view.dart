// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'stores_controller.dart';

class StoreQrScreen extends StatefulWidget {
  final String? storeName;

  const StoreQrScreen({
    super.key,
    this.storeName,
  });

  @override
  State<StoreQrScreen> createState() => _StoreQrScreenState();
}

class _StoreQrScreenState extends State<StoreQrScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _brightGreen = Color(0xFF1ED760);

  late final String _effectiveStoreName;
  late final String _effectiveStoreId;

  StoresController get _controller => Get.isRegistered<StoresController>()
      ? Get.find<StoresController>()
      : Get.put(StoresController());

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map) {
      _effectiveStoreName =
          widget.storeName ??
          (args['storeName']?.toString().trim().isNotEmpty == true
              ? args['storeName'].toString()
              : 'FreshMart Supermarket');
      _effectiveStoreId = args['storeId']?.toString() ?? 'store_freshmart';
    } else if (args is String && args.isNotEmpty) {
      _effectiveStoreName = widget.storeName ?? args;
      _effectiveStoreId = 'store_freshmart';
    } else {
      _effectiveStoreName = widget.storeName ?? 'FreshMart Supermarket';
      _effectiveStoreId = 'store_freshmart';
    }
    _controller.loadStoreQr(_effectiveStoreId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      body: Stack(
        children: [
          // Top Subtle Tricolor Accent Ribbon
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 55),
              painter: _TopThinTricolorPainter(),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.w(24),
                    vertical: Responsive.h(16),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          (constraints.maxHeight - Responsive.h(32))
                              .clamp(0.0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SizedBox(height: Responsive.h(16)),

                            // App Bar Row
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => Get.back<void>(),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    _effectiveStoreName,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(20),
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 48),
                              ],
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: Responsive.h(20),
                          ),
                          child: Column(
                            children: [
                              // White Rounded QR Card with Center Brand Logo
                              Container(
                                width: Responsive.w(260),
                                height: Responsive.w(260),
                                padding: EdgeInsets.all(Responsive.w(22)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    Responsive.r(24),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 24,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.qr_code_2_rounded,
                                      size: Responsive.w(210),
                                      color: Colors.black,
                                    ),
                                    Container(
                                      width: Responsive.w(54),
                                      height: Responsive.w(54),
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          Responsive.r(12),
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/images/app_logo.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: Responsive.h(26)),

                              // Scan Successful Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const CircleAvatar(
                                    radius: 17,
                                    backgroundColor: _brightGreen,
                                    child: Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Scan Successful!',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(22),
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),
                              Text(
                                'Check-in Complete',
                                style: TextStyle(
                                  fontSize: Responsive.sp(16.5),
                                  color: const Color(0xFFD6E0EB),
                                ),
                              ),
                              const SizedBox(height: 6),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: Responsive.sp(17),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: 'Earn ',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    TextSpan(
                                      text: '5% Cashback',
                                      style: TextStyle(
                                        color: _brightGreen,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Back to Home Button
                        Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: Responsive.h(54),
                              child: ElevatedButton(
                                onPressed: () => Get.offAllNamed(AppRoutes.home),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryRed,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      Responsive.r(14),
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Back to Home',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16.5),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopThinTricolorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final saffron = Path()
      ..moveTo(0, 18)
      ..quadraticBezierTo(w * 0.4, 2, w, 12)
      ..lineTo(w, 22)
      ..quadraticBezierTo(w * 0.4, 10, 0, 22)
      ..close();
    canvas.drawPath(saffron, Paint()..color = const Color(0xFFFF8C00));

    final white = Path()
      ..moveTo(0, 22)
      ..quadraticBezierTo(w * 0.4, 10, w, 22)
      ..lineTo(w, 30)
      ..quadraticBezierTo(w * 0.4, 17, 0, 26)
      ..close();
    canvas.drawPath(white, Paint()..color = Colors.white);

    final green = Path()
      ..moveTo(0, 26)
      ..quadraticBezierTo(w * 0.4, 17, w, 30)
      ..lineTo(w, 40)
      ..quadraticBezierTo(w * 0.4, 26, 0, 30)
      ..close();
    canvas.drawPath(green, Paint()..color = const Color(0xFF138808));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
