// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'shopping_list_controller.dart';

class ThreeStoreComparisonScreen extends StatefulWidget {
  const ThreeStoreComparisonScreen({super.key});

  @override
  State<ThreeStoreComparisonScreen> createState() =>
      _ThreeStoreComparisonScreenState();
}

class _ThreeStoreComparisonScreenState
    extends State<ThreeStoreComparisonScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF22B14C);

  ShoppingListController get _controller =>
      Get.isRegistered<ShoppingListController>()
          ? Get.find<ShoppingListController>()
          : Get.put(ShoppingListController());

  @override
  void initState() {
    super.initState();
    _controller.compareThreeStores();
  }

  @override
  Widget build(BuildContext context) {

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(12),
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
                    '3-Store Comparison',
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
                6,
                Responsive.w(20),
                Responsive.h(30),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Product Header Card
                      Container(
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
                        child: Row(
                          children: [
                            Container(
                              width: Responsive.w(90),
                              height: Responsive.h(92),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F3F7),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                              child: Icon(
                                Icons.local_laundry_service_rounded,
                                size: Responsive.w(50),
                                color: const Color(0xFF455A64),
                              ),
                            ),
                            SizedBox(width: Responsive.w(18)),
                            Expanded(
                              child: Text(
                                'Washing Machine\n8kg',
                                style: TextStyle(
                                  fontSize: Responsive.sp(20),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 3. 3-Store Price Comparison Card
                      Container(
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
                        child: Obx(
                          () => ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _controller.comparedStores.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              color: Color(0xFFEDF1F5),
                            ),
                            itemBuilder: (context, index) {
                              final s = _controller.comparedStores[index];
                              final isBest = s['isBest'] as bool;
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(18),
                                vertical: Responsive.h(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s['name'] as String,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(17.5),
                                            fontWeight: FontWeight.w800,
                                            color: isBest
                                                ? _navy
                                                : const Color(0xFF33475B),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          s['price'] as String,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(20),
                                            fontWeight: FontWeight.w900,
                                            color: _navy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isBest)
                                    GestureDetector(
                                      onTap: () =>
                                          Get.toNamed(AppRoutes.reservation),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _green,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                        child: Text(
                                          'Best Deal',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: Responsive.sp(13.5),
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    TextButton(
                                      onPressed: () =>
                                          Get.toNamed(AppRoutes.reservation),
                                      style: TextButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFFFD9DC),
                                        foregroundColor: _primaryRed,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(14),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 4. Green Savings Highlight Box
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(20),
                          vertical: Responsive.h(20),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F8EC),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          border: Border.all(
                            color: const Color(0xFFB5E6C4),
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                            SizedBox(width: Responsive.w(16)),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Save ₹1,000',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(21),
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFF145A26),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'with Reliance Smart',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1E6E33),
                                    ),
                                  ),
                                ],
                              ),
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
