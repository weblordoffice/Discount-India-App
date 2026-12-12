import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/customer_mock_data.dart';
import '../main/customer_main_controller.dart';
import '../widgets/customer_widgets.dart';

/// Screen 7: Nearby Stores with custom interactive city map & store list.
class NearbyStoresView extends GetView<CustomerMainController> {
  const NearbyStoresView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.horizontalPadding,
                  r.h(14),
                  r.horizontalPadding,
                  r.h(12),
                ),
                child: CustomTextField(
                  hintText: 'Search nearby stores...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onChanged: (v) => controller.storeQuery.value = v,
                ),
              ),

              // Vector Map Preview
              Padding(
                padding: EdgeInsets.symmetric(horizontal: r.horizontalPadding),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: r.h(230),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF4FA),
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            CustomPaint(
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                              painter: const _CityMapPainter(),
                            ),
                            // Current User Blue Pulse Dot
                            Positioned(
                              left: constraints.maxWidth * 0.48 - 18,
                              top: constraints.maxHeight * 0.50 - 18,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.18,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Container(
                                    width: 15,
                                    height: 15,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Store Pins
                            ...CustomerMockData.stores.map((store) {
                              return Positioned(
                                left:
                                    constraints.maxWidth * store.mapPosition.dx -
                                    16,
                                top:
                                    constraints.maxHeight *
                                        store.mapPosition.dy -
                                    32,
                                child: GestureDetector(
                                  onTap: () => Get.toNamed(
                                    AppRoutes.storeDetail,
                                    arguments: store,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 34,
                                  ),
                                ),
                              );
                            }),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: r.h(14)),

              // Store List
              Expanded(
                child: Obx(() {
                  final stores = controller.filteredStores;
                  if (stores.isEmpty) {
                    return const Center(
                      child: Text(
                        'No matching stores found.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      r.horizontalPadding,
                      4,
                      r.horizontalPadding,
                      r.h(16),
                    ),
                    itemCount: stores.length,
                    separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                    itemBuilder: (context, index) {
                      final store = stores[index];
                      return _StoreListCard(
                        store: store,
                        onTap: () => Get.toNamed(
                          AppRoutes.storeDetail,
                          arguments: store,
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreListCard extends StatelessWidget {
  const _StoreListCard({required this.store, required this.onTap});

  final StoreModel store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            StoreThumbnail(accentColor: store.accentColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        store.distance,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.accentOrange,
                        size: 16,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        store.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          store.discountText,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.merchantGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  const _CityMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle green park blocks
    final parkPaint = Paint()..color = const Color(0xFFDDF3E4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.14, w * 0.24, h * 0.26),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.68, h * 0.54, w * 0.24, h * 0.30),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    // City roads
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, h * 0.30), Offset(w, h * 0.42), roadPaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.62), roadPaint);
    canvas.drawLine(Offset(w * 0.34, 0), Offset(w * 0.42, h), roadPaint);
    canvas.drawLine(Offset(w * 0.72, 0), Offset(w * 0.64, h), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
