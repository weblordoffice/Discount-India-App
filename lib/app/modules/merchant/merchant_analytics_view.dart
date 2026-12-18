// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant sales performance and deal analytics screen.
class MerchantAnalyticsScreen extends StatelessWidget {
  const MerchantAnalyticsScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  static const List<String> _ranges = ['7 Days', '30 Days', '90 Days'];

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final controller = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());

    return AppBackgroundScaffold(
      overlayOpacity: 0.24,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 2),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.sp(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Sales Analytics',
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
                SizedBox(width: Responsive.w(48)),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadAnalytics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(4),
                horizontalPad,
                Responsive.h(24),
              ),
              child: ResponsiveContainer(
                child: Obx(() {
                  final series = controller.chartSeries.isNotEmpty
                      ? controller.chartSeries.toList()
                      : const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Time Range Filter Chips
                      Row(
                        children: _ranges.map((range) {
                          final isSelected =
                              range == controller.selectedRange.value;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => controller.setRange(range),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: Responsive.h(38),
                                margin: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(4),
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color:
                                      isSelected ? _primaryRed : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? _primaryRed
                                        : const Color(0xFFD5DEE7),
                                  ),
                                ),
                                child: Text(
                                  range,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12.5),
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : _navy,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 2. KPI Grid
                      Row(
                        children: [
                          Expanded(
                            child: _metricCard(
                              label: 'Total Revenue',
                              value: controller.todaySales.value,
                              trend: controller.growthLabel.value,
                              icon: Icons.currency_rupee_rounded,
                              color: _green,
                            ),
                          ),
                          SizedBox(width: Responsive.w(12)),
                          Expanded(
                            child: _metricCard(
                              label: 'Total Orders',
                              value: controller.todayOrdersCount.value,
                              trend: controller.ordersTrend.value,
                              icon: Icons.shopping_bag_rounded,
                              color: _primaryRed,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 3. Revenue Chart Card
                      Container(
                        width: double.infinity,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Revenue Trend',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(16),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                SizedBox(width: Responsive.w(8)),
                                Text(
                                  controller.selectedRange.value,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12.5),
                                    fontWeight: FontWeight.w700,
                                    color: _primaryRed,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: Responsive.h(14)),
                            if (controller.isLoading.value &&
                                controller.chartSeries.isEmpty)
                              const AppLoadingSkeleton(itemCount: 1)
                            else ...[
                              SizedBox(
                                height: Responsive.h(150),
                                width: double.infinity,
                                child: CustomPaint(
                                  painter:
                                      _SalesAreaChartPainter(values: series),
                                ),
                              ),
                              SizedBox(height: Responsive.h(8)),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: controller.chartLabels
                                    .map(
                                      (label) => Text(label, style: _axisStyle),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(20)),

                      // 4. Top Performing Deals
                      Text(
                        'Top Performing Offers',
                        style: TextStyle(
                          fontSize: Responsive.sp(17),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(10)),
                      if (controller.isLoading.value &&
                          controller.topDeals.isEmpty)
                        const AppLoadingSkeleton(itemCount: 2)
                      else if (controller.topDeals.isEmpty)
                        AppEmptyState(
                          icon: Icons.insights_outlined,
                          title: controller.errorMessage.value.isNotEmpty
                              ? controller.errorMessage.value
                              : 'No offer analytics yet',
                          subtitle: 'Pull down to refresh analytics',
                        )
                      else
                        ...controller.topDeals.map((deal) {
                          return Container(
                            margin: EdgeInsets.only(bottom: Responsive.h(10)),
                            padding: EdgeInsets.all(Responsive.w(14)),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(16),
                              ),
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
                                  width: Responsive.w(42),
                                  height: Responsive.w(42),
                                  decoration: BoxDecoration(
                                    color: _primaryRed.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      Responsive.r(12),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.local_offer_rounded,
                                    color: _primaryRed,
                                    size: Responsive.sp(20),
                                  ),
                                ),
                                SizedBox(width: Responsive.w(12)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (deal['title'] ?? '').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(14),
                                          fontWeight: FontWeight.w700,
                                          color: _navy,
                                        ),
                                      ),
                                      Text(
                                        (deal['redemptions'] ?? '').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(12),
                                          color: const Color(0xFF5A6B7C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      (deal['revenue'] ?? '').toString(),
                                      style: TextStyle(
                                        fontSize: Responsive.sp(15),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    Text(
                                      (deal['growth'] ?? '').toString(),
                                      style: TextStyle(
                                        fontSize: Responsive.sp(11.5),
                                        fontWeight: FontWeight.w700,
                                        color: _green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  );
                }),
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _axisStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: Color(0xFF7A8B9C),
  );

  Widget _metricCard({
    required String label,
    required String value,
    required String trend,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(Responsive.w(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.r(18)),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Responsive.w(7)),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Responsive.r(10)),
                ),
                child: Icon(icon, color: color, size: Responsive.sp(18)),
              ),
              const Spacer(),
              Text(
                trend,
                style: TextStyle(
                  fontSize: Responsive.sp(12),
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
            ],
          ),
          SizedBox(height: Responsive.h(10)),
          Text(
            value,
            style: TextStyle(
              fontSize: Responsive.sp(21),
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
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
}

class _SalesAreaChartPainter extends CustomPainter {
  final List<double> values;

  const _SalesAreaChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final gridPaint = Paint()
      ..color = const Color(0xFFE6ECF2)
      ..strokeWidth = 1;

    for (var i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final stepX = size.width / (values.length - 1);
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height * (1 - values[i].clamp(0.1, 0.95));
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      linePath.cubicTo(
        midX,
        points[i].dy,
        midX,
        points[i + 1].dy,
        points[i + 1].dx,
        points[i + 1].dy,
      );
    }

    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFE30613).withValues(alpha: 0.25),
          const Color(0xFFE30613).withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = const Color(0xFFE30613)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    final dotFill = Paint()..color = Colors.white;
    final dotBorder = Paint()
      ..color = const Color(0xFFE30613)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (final pt in points) {
      canvas.drawCircle(pt, 4.5, dotFill);
      canvas.drawCircle(pt, 4.5, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _SalesAreaChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
