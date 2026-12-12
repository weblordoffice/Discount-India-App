import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';

/// Screen 5 (Merchant): Analytics with custom vector green revenue chart.
class MerchantAnalyticsView extends StatefulWidget {
  const MerchantAnalyticsView({super.key});

  @override
  State<MerchantAnalyticsView> createState() => _MerchantAnalyticsViewState();
}

class _MerchantAnalyticsViewState extends State<MerchantAnalyticsView> {
  String _range = 'Last 30 Days';

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Analytics',
                  style: TextStyle(
                    fontSize: r.sp(22),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(12)),
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _range,
                        items: const ['Last 7 Days', 'Last 30 Days', 'Last 90 Days']
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 15,
                                      color: AppColors.merchantGreen,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      e,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _range = v);
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.h(16)),

                // Green Area Chart Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: r.h(170),
                        width: double.infinity,
                        child: const CustomPaint(painter: _GreenChartPainter()),
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '1 Nov',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '15 Nov',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '30 Nov',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(16)),

                const _AnalyticsStatCard(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Total Revenue',
                  value: '₹1,25,750',
                  iconBg: Color(0xFFDCFCE7),
                  iconColor: AppColors.merchantGreen,
                ),
                SizedBox(height: r.h(10)),
                const _AnalyticsStatCard(
                  icon: Icons.receipt_long_rounded,
                  label: 'Total Bills',
                  value: '428',
                  iconBg: Color(0xFFEFF5FF),
                  iconColor: AppColors.primary,
                ),
                SizedBox(height: r.h(10)),
                const _AnalyticsStatCard(
                  icon: Icons.groups_rounded,
                  label: 'Repeat Customers',
                  value: '124',
                  iconBg: Color(0xFFDCFCE7),
                  iconColor: AppColors.merchantGreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyticsStatCard extends StatelessWidget {
  const _AnalyticsStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconBg,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GreenChartPainter extends CustomPainter {
  const _GreenChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (var i = 1; i <= 3; i++) {
      final y = h * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    const points = [
      Offset(0.05, 0.72),
      Offset(0.18, 0.45),
      Offset(0.30, 0.56),
      Offset(0.45, 0.25),
      Offset(0.60, 0.46),
      Offset(0.75, 0.60),
      Offset(0.86, 0.22),
      Offset(0.96, 0.35),
    ];

    final linePath = Path()..moveTo(points.first.dx * w, points.first.dy * h);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx * w, points[i].dy * h);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx * w, h)
      ..lineTo(points.first.dx * w, h)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.merchantGreen.withValues(alpha: 0.28),
            AppColors.merchantGreen.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.merchantGreen
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dotFill = Paint()..color = Colors.white;
    final dotStroke = Paint()
      ..color = AppColors.merchantGreen
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    for (final p in points) {
      final offset = Offset(p.dx * w, p.dy * h);
      canvas.drawCircle(offset, 4, dotFill);
      canvas.drawCircle(offset, 4, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
