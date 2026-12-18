// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'compare_controller.dart';

class PriceComparisonScreen extends StatefulWidget {
  const PriceComparisonScreen({super.key});

  @override
  State<PriceComparisonScreen> createState() => _PriceComparisonScreenState();
}

class _PriceComparisonScreenState extends State<PriceComparisonScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  CompareController get _controller => Get.isRegistered<CompareController>()
      ? Get.find<CompareController>()
      : Get.put(CompareController());

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    final productId = args is Map ? args['productId']?.toString() : null;
    final query = args is Map ? args['query']?.toString() : null;
    _controller.compareProduct(productId: productId, query: query);
  }

  @override
  Widget build(BuildContext context) {

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      useSafeArea: false,
      body: Column(
        children: [
          // 1. Curved Red Header with "AI Verdict" Pill
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              MediaQuery.of(context).padding.top + 12,
              Responsive.w(18),
              Responsive.h(22),
            ),
            decoration: BoxDecoration(
              color: _primaryRed,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(Responsive.r(26)),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: Responsive.w(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Price Comparison',
                    style: TextStyle(
                      fontSize: Responsive.sp(20),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'AI Verdict',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.sp(12),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Scrollable Comparison Body
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(18),
                Responsive.h(18),
                Responsive.w(18),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Summary Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(14)),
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
                        child: Row(
                          children: [
                            Container(
                              width: Responsive.w(70),
                              height: Responsive.h(80),
                              decoration: BoxDecoration(
                                color: _primaryRed,
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(12)),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Amul\nTaaza',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: Responsive.sp(13),
                                ),
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Amul Taaza Milk',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(18),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '500ml',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      color: const Color(0xFF5A6B7C),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        '4.5 ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: Responsive.sp(14),
                                          color: _navy,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Color(0xFFFFB300),
                                        size: 16,
                                      ),
                                      Flexible(
                                        child: Text(
                                          ' (12k reviews)',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(13),
                                            color: const Color(0xFF6B7B8C),
                                          ),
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

                      SizedBox(height: Responsive.h(16)),

                      // Green "Best Price Found!" Highlight Box
                      Container(
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F7EA),
                          borderRadius: BorderRadius.circular(Responsive.r(16)),
                          border: Border.all(color: const Color(0xFFB7E4BF)),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 22,
                              backgroundColor: _green,
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Best Price Found!',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(17),
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF145A26),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Obx(
                                    () => Text(
                                      _controller.bestStoreSummary.value,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(14.5),
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1F6F33),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: _green,
                              size: 26,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(20)),

                      Text(
                        'Compare Prices',
                        style: TextStyle(
                          fontSize: Responsive.sp(18),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(10)),

                      // Store Comparison White Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Obx(
                          () => ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _controller.stores.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final s = _controller.stores[index];
                              final isBest = s['badge'] != null;
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: s['color'] as Color,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  s['tag'] as String,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              title: Text(
                                s['name'] as String,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: Responsive.sp(15.5),
                                  color: _navy,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s['price'] as String,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(16.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  if (isBest) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _primaryRed,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        s['badge'] as String,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: Responsive.sp(11.5),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: isBest
                                        ? _primaryRed
                                        : const Color(0xFF8C9AA8),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // Lavender-Blue AI Suggestion Card
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.aiAssistant),
                        child: Container(
                          padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF0FF),
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          border: Border.all(color: const Color(0xFFC5D4FF)),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 26,
                              backgroundColor: Color(0xFF4B6BFB),
                              child: Icon(
                                Icons.smart_toy_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AI Suggestion',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(16.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Buy from Amul Store to save 11% more!',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14),
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF233863),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF3949AB),
                            ),
                          ],
                        ),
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
