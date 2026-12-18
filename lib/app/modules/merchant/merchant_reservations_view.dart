// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import 'merchant_orders_controller.dart';

/// Merchant reservations management screen for pending and completed pickups.
class MerchantReservationsScreen extends StatefulWidget {
  const MerchantReservationsScreen({super.key});

  @override
  State<MerchantReservationsScreen> createState() =>
      _MerchantReservationsScreenState();
}

class _MerchantReservationsScreenState
    extends State<MerchantReservationsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantOrdersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantOrdersController>()
        ? Get.find<MerchantOrdersController>()
        : Get.put(MerchantOrdersController());
    _controller.loadReservations();
  }

  void _showReservationActionSheet(int index, Map<String, dynamic> res) {
    final id = (res['billNumber'] ?? res['id'] ?? '#RES').toString();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update Reservation $id',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, color: _navy),
              title: const Text('Mark as Confirmed'),
              onTap: () {
                _controller.updateReservationStatus(index, 'Confirmed');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.done_all_rounded, color: _green),
              title: const Text('Mark as Completed (Picked Up)'),
              onTap: () {
                _controller.updateReservationStatus(index, 'Completed');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.h(12),
              Responsive.w(16),
              Responsive.h(12),
            ),
            child: Row(
              children: [
                _navyBackButton(),
                Expanded(
                  child: Text(
                    'Reservations',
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
                SizedBox(width: Responsive.w(40)),
              ],
            ),
          ),

          // 2. Filter Tabs
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            child: Obx(() {
              final tab = _controller.selectedReservationTab.value;
              final pendingCount = _controller.reservations
                  .where(
                    (r) =>
                        (r['status'] ?? 'Pending').toString().toLowerCase() !=
                        'completed',
                  )
                  .length;
              return Row(
                children: [
                  _filterPill(
                    label: 'Pending ($pendingCount)',
                    isSelected: tab == 'Pending',
                    onTap: () =>
                        _controller.selectedReservationTab.value = 'Pending',
                  ),
                  SizedBox(width: Responsive.w(12)),
                  _filterPill(
                    label: 'Completed',
                    isSelected: tab == 'Completed',
                    onTap: () =>
                        _controller.selectedReservationTab.value = 'Completed',
                  ),
                ],
              );
            }),
          ),

          SizedBox(height: Responsive.h(16)),

          // 3. Reservation Cards + Bottom Pickup Illustration
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadReservations,
              child: Obx(() {
                if (_controller.isLoadingReservations.value &&
                    _controller.reservations.isEmpty) {
                  return ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    children: const [AppLoadingSkeleton(itemCount: 3)],
                  );
                }

                final filtered = _controller.filteredReservations;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    0,
                    horizontalPad,
                    Responsive.h(28),
                  ),
                  children: [
                    if (filtered.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: Responsive.h(30)),
                        child: AppEmptyState(
                          icon: Icons.event_available_outlined,
                          title:
                              'No ${_controller.selectedReservationTab.value.toLowerCase()} reservations',
                          subtitle: 'Store pickup reservations will appear here',
                        ),
                      )
                    else
                      ...List.generate(filtered.length, (index) {
                        final res = filtered[index];
                        final status = (res['status'] ?? 'Pending').toString();
                        final isPending = status.toLowerCase() == 'pending';
                        final id =
                            (res['billNumber'] ?? res['id'] ?? '#RES')
                                .toString();
                        final customer =
                            (res['customerName'] ??
                                    res['customer'] ??
                                    'Customer')
                                .toString();
                        final time =
                            (res['createdAt'] ?? res['time'] ?? '').toString();

                        return InkWell(
                          onTap: () => _showReservationActionSheet(index, res),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          child: Container(
                            margin: EdgeInsets.only(bottom: Responsive.h(14)),
                            padding: EdgeInsets.all(Responsive.w(16)),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(20),
                              ),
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        id.startsWith('#') ? id : '#$id',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(18),
                                          fontWeight: FontWeight.w900,
                                          color: _navy,
                                        ),
                                      ),
                                      SizedBox(height: Responsive.h(3)),
                                      Text(
                                        customer,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(16),
                                          fontWeight: FontWeight.w700,
                                          color: _navy,
                                        ),
                                      ),
                                      if (time.isNotEmpty) ...[
                                        SizedBox(height: Responsive.h(6)),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.access_time_rounded,
                                              size: Responsive.sp(15),
                                              color: const Color(0xFF5A6B7C),
                                            ),
                                            SizedBox(width: Responsive.w(5)),
                                            Expanded(
                                              child: Text(
                                                time,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: Responsive.sp(13.5),
                                                  color:
                                                      const Color(0xFF5A6B7C),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(width: Responsive.w(8)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.w(14),
                                    vertical: Responsive.h(6),
                                  ),
                                  decoration: BoxDecoration(
                                    color: isPending
                                        ? const Color(0xFFFFF0C2)
                                        : const Color(0xFFE6F7EA),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13),
                                      fontWeight: FontWeight.w800,
                                      color: isPending
                                          ? const Color(0xFF9A6700)
                                          : _green,
                                    ),
                                  ),
                                ),
                                SizedBox(width: Responsive.w(6)),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Color(0xFF5A6B7C),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                SizedBox(height: Responsive.h(24)),
                Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: Responsive.w(92),
                          height: Responsive.w(92),
                          decoration: BoxDecoration(
                            color: _primaryRed.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              Responsive.r(24),
                            ),
                          ),
                          child: Icon(
                            Icons.shopping_bag_rounded,
                            color: _primaryRed,
                            size: Responsive.sp(52),
                          ),
                        ),
                        const Positioned(
                          right: -12,
                          bottom: -6,
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Color(0xFF1976D2),
                            child: CircleAvatar(
                              radius: 17,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.access_time_filled_rounded,
                                color: _navy,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Responsive.h(16)),
                    Text(
                      'Pickup on Time',
                      style: TextStyle(
                        fontSize: Responsive.sp(20),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(2)),
                    Text(
                      'Happy Customers',
                      style: TextStyle(
                        fontSize: Responsive.sp(15),
                        color: const Color(0xFF5A6B7C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: Responsive.h(44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? _primaryRed : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? _primaryRed : const Color(0xFFD5DEE7),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: Responsive.sp(14.5),
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : _navy,
            ),
          ),
        ),
      ),
    );
  }

  Widget _navyBackButton() {
    return GestureDetector(
      onTap: () => Get.back<void>(),
      child: const CircleAvatar(
        radius: 19,
        backgroundColor: _navy,
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 16,
        ),
      ),
    );
  }
}
