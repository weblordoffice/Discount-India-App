import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';

/// Screen 23: Live Delivery Tracking (Blue Theme).
class CustomerDeliveryTrackingView extends StatelessWidget {
  const CustomerDeliveryTrackingView({super.key});

  static const _steps = [
    'Order\nPlaced',
    'Preparing',
    'Out for\nDelivery',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    const activeIndex = 2;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Delivery Tracking',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 4-step stepper
                Row(
                  children: List.generate(_steps.length, (i) {
                    final done = i <= activeIndex;
                    return Expanded(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 2.5,
                                  color: i == 0
                                      ? Colors.transparent
                                      : (done
                                          ? AppColors.success
                                          : AppColors.border),
                                ),
                              ),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: done
                                      ? (i == activeIndex
                                          ? AppColors.primary
                                          : AppColors.success)
                                      : AppColors.surfaceSubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  i == activeIndex
                                      ? Icons.delivery_dining_rounded
                                      : Icons.check_rounded,
                                  size: 15,
                                  color: done
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 2.5,
                                  color: i == _steps.length - 1
                                      ? Colors.transparent
                                      : (i < activeIndex
                                          ? AppColors.success
                                          : AppColors.border),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _steps[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: done
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: done
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                SizedBox(height: r.h(22)),

                // Rider Hero Illustration
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.customerCardStart,
                        AppColors.customerCardEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delivery_dining_rounded,
                          color: AppColors.primary,
                          size: 46,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your order is on the way!',
                        style: TextStyle(
                          fontSize: r.sp(18),
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Arriving in 20 min',
                        style: TextStyle(
                          fontSize: r.sp(13.5),
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(16)),

                // Mini Route Map Card
                Container(
                  height: r.h(135),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FA),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const CustomPaint(painter: _TrackingRoutePainter()),
                ),
                SizedBox(height: r.h(16)),

                // Delivery Partner Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xFFE0ECFF),
                        child: Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Partner',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              'Rohit Kumar',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => CustomSnackbar.info(
                          'Calling Rohit Kumar...',
                          title: 'Delivery Partner',
                        ),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.call_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(12)),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.pin_drop_outlined,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tracking ID',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '#DLV123456',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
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

class _TrackingRoutePainter extends CustomPainter {
  const _TrackingRoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, h * 0.4), Offset(w, h * 0.55), roadPaint);
    canvas.drawLine(Offset(w * 0.45, 0), Offset(w * 0.55, h), roadPaint);

    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(w * 0.22, h * 0.65)
      ..quadraticBezierTo(w * 0.5, h * 0.25, w * 0.78, h * 0.48);

    canvas.drawPath(path, routePaint);

    // Start (Rider) & End (Home) dots
    canvas.drawCircle(
      Offset(w * 0.22, h * 0.65),
      8,
      Paint()..color = AppColors.primary,
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.48),
      8,
      Paint()..color = AppColors.success,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
