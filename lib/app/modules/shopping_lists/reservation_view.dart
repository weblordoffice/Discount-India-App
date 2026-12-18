// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'shopping_list_controller.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  int _selectedStoreIndex = 0;

  ShoppingListController get _controller =>
      Get.isRegistered<ShoppingListController>()
          ? Get.find<ShoppingListController>()
          : Get.put(ShoppingListController());

  List<Map<String, String>> get _stores => _controller.reservationStores;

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
                    'Reservation',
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
                4,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Product Summary Card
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
                            IconButton(
                              onPressed: () {
                                final storeName = _stores.isNotEmpty
                                    ? (_stores.first['name'] ?? 'Partner Store')
                                    : 'Partner Store';
                                SharePlus.instance.share(
                                  ShareParams(
                                    text:
                                        'My Discount India Reservation at $storeName is reserved for 2 hours!',
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.share_outlined,
                                color: _navy,
                                size: 22,
                              ),
                            ),
                            Container(
                              width: Responsive.w(78),
                              height: Responsive.h(68),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0F1),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                              child: Icon(
                                Icons.directions_run_rounded,
                                color: _primaryRed,
                                size: Responsive.w(40),
                              ),
                            ),
                            SizedBox(width: Responsive.w(16)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nike Shoes',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(19),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹3,499',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(20),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      Text(
                        'Select Store',
                        style: TextStyle(
                          fontSize: Responsive.sp(18),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),

                      SizedBox(height: Responsive.h(12)),

                      // 3. Store Radio Selection Card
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
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _stores.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFFEDF1F5),
                          ),
                          itemBuilder: (context, index) {
                            final store = _stores[index];
                            final isSelected = index == _selectedStoreIndex;
                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedStoreIndex = index),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(16),
                                  vertical: Responsive.h(16),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? _primaryRed
                                              : const Color(0xFFC4CFD9),
                                          width: 2.2,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: const BoxDecoration(
                                                  color: _primaryRed,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    SizedBox(width: Responsive.w(14)),
                                    Expanded(
                                      child: Text(
                                        store['name']!,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(15.5),
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: _navy,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      store['distance']!,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(14),
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF5A6B7C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 4. 2-Hour Reservation Info Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(18)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FC),
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          border: Border.all(color: const Color(0xFFC8DCF4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              color: _navy,
                              size: 32,
                            ),
                            SizedBox(width: Responsive.w(16)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reserved for 2 hours',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(16.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Visit store and buy',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      color: const Color(0xFF4A5D73),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 5. Confirm Reservation CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: () async {
                            final chosen = _stores[_selectedStoreIndex];
                            await _controller.reserveAtStore(
                              chosen['id'] ?? 'store_reliance',
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Reserved at ${chosen['name']} for 2 hours!',
                                ),
                                backgroundColor: const Color(0xFF138808),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(14)),
                            ),
                          ),
                          child: Text(
                            'Confirm Reservation',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                            ),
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
