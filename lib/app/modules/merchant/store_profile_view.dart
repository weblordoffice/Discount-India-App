// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant store profile screen displaying store details, ratings, and timings.
class StoreProfileScreen extends StatelessWidget {
  const StoreProfileScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final controller = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());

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
                    'Store Profile',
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
                IconButton(
                  onPressed: () => _showEditStoreSheet(context, controller),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: _navy,
                    size: Responsive.sp(22),
                  ),
                ),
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
                  Responsive.h(28),
                ),
                child: ResponsiveContainer(
                  child: Obx(
                    () => Column(
                      children: [
                        // 2. Store Banner + Details Combined White Card
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              Responsive.r(22),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _navy.withValues(alpha: 0.08),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () => _pickAndUploadStoreImage(
                                  context,
                                  controller,
                                ),
                                child: Container(
                                  height: Responsive.h(165),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF2E7D32),
                                        Color(0xFF4CAF50),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(Responsive.r(22)),
                                    ),
                                  ),
                                child: controller.storeImageUrl.value.isNotEmpty
                                    ? AppNetworkImage(
                                        imageUrl:
                                            controller.storeImageUrl.value,
                                        fallbackIcon: Icons.storefront_rounded,
                                        fallbackColor: Colors.white,
                                        iconSize: Responsive.sp(52),
                                        width: double.infinity,
                                        height: Responsive.h(165),
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(
                                            Responsive.r(22),
                                          ),
                                        ),
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.storefront_rounded,
                                            color: Colors.white,
                                            size: Responsive.sp(52),
                                          ),
                                          SizedBox(height: Responsive.h(6)),
                                          Text(
                                            controller.storeName.value
                                                .split(' ')
                                                .first,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(26),
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(Responsive.w(18)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            controller.storeName.value,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(19.5),
                                              fontWeight: FontWeight.w800,
                                              color: _navy,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: Responsive.w(6)),
                                        Icon(
                                          Icons.verified_rounded,
                                          color: const Color(0xFF1976D2),
                                          size: Responsive.sp(22),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: Responsive.h(8)),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.star_rounded,
                                          color: const Color(0xFFFFB300),
                                          size: Responsive.sp(20),
                                        ),
                                        SizedBox(width: Responsive.w(5)),
                                        Text(
                                          controller.storeRating.value,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(15),
                                            fontWeight: FontWeight.w800,
                                            color: _navy,
                                          ),
                                        ),
                                        SizedBox(width: Responsive.w(5)),
                                        Text(
                                          controller.storeReviews.value,
                                          style: TextStyle(
                                            fontSize: Responsive.sp(14.5),
                                            color: const Color(0xFF5A6B7C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (controller
                                        .storeAddress.value.isNotEmpty) ...[
                                      SizedBox(height: Responsive.h(16)),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            color: _navy,
                                            size: Responsive.sp(22),
                                          ),
                                          SizedBox(width: Responsive.w(10)),
                                          Expanded(
                                            child: Text(
                                              controller.storeAddress.value,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(15),
                                                color: _navy,
                                                height: 1.35,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (controller
                                        .storePhone.value.isNotEmpty) ...[
                                      SizedBox(height: Responsive.h(12)),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_outlined,
                                            color: _navy,
                                            size: Responsive.sp(21),
                                          ),
                                          SizedBox(width: Responsive.w(10)),
                                          Expanded(
                                            child: Text(
                                              controller.storePhone.value,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(15),
                                                fontWeight: FontWeight.w600,
                                                color: _navy,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(16)),

                        // 3. Store Timings Card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(Responsive.w(18)),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    color: _navy,
                                    size: Responsive.sp(24),
                                  ),
                                  SizedBox(width: Responsive.w(10)),
                                  Expanded(
                                    child: Text(
                                      'Store Timings',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(18),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: controller.toggleStoreOpen,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Responsive.w(14),
                                        vertical: Responsive.h(5),
                                      ),
                                      decoration: BoxDecoration(
                                        color: controller.isStoreOpen.value
                                            ? const Color(0xFFE6F7EA)
                                            : const Color(0xFFFFEBEE),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        controller.isStoreOpen.value
                                            ? 'Open'
                                            : 'Closed',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13),
                                          fontWeight: FontWeight.w800,
                                          color: controller.isStoreOpen.value
                                              ? _green
                                              : _primaryRed,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: Responsive.h(12)),
                              Padding(
                                padding: EdgeInsets.only(left: Responsive.w(34)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mon - Sun',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(15),
                                        color: const Color(0xFF4A5D73),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(4)),
                                    Text(
                                      controller.storeTimings.value,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(17),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    if (controller
                                        .storeCategory.value.isNotEmpty) ...[
                                      SizedBox(height: Responsive.h(6)),
                                      Text(
                                        controller.storeCategory.value,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF5A6B7C),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(20)),

                        // 4. Edit Profile CTA Button
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.h(54),
                          child: ElevatedButton(
                            onPressed: () =>
                                _showEditStoreSheet(context, controller),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shadowColor: _primaryRed.withValues(alpha: 0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Responsive.r(14),
                                ),
                              ),
                            ),
                            child: Text(
                              'Edit Profile',
                              style: TextStyle(
                                fontSize: Responsive.sp(17),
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
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadStoreImage(
    BuildContext context,
    MerchantDashboardController controller,
  ) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (picked == null) return;
    final ok = await controller.uploadStoreImage(picked.path);
    Get.snackbar(
      ok ? 'Updated' : 'Upload Failed',
      ok ? 'Store image uploaded!' : 'Could not upload store image.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showEditStoreSheet(
    BuildContext context,
    MerchantDashboardController controller,
  ) {
    final nameCtrl = TextEditingController(text: controller.storeName.value);
    final addrCtrl = TextEditingController(text: controller.storeAddress.value);
    final phoneCtrl = TextEditingController(text: controller.storePhone.value);
    final timingsCtrl =
        TextEditingController(text: controller.storeTimings.value);
    final categoryCtrl =
        TextEditingController(text: controller.storeCategory.value);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Store Profile',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Store Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addrCtrl,
              decoration: const InputDecoration(
                labelText: 'Store Address',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact Phone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: timingsCtrl,
              decoration: const InputDecoration(
                labelText: 'Store Timings',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () async {
                          await controller.updateStoreProfile(
                            name: nameCtrl.text,
                            address: addrCtrl.text,
                            phone: phoneCtrl.text,
                            category: categoryCtrl.text,
                            timings: timingsCtrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Store profile updated'),
                                backgroundColor: _green,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
