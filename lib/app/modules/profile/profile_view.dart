// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/location_picker_sheet.dart';
import '../../routes/app_routes.dart';
import 'profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 1) {
      Get.toNamed(AppRoutes.stores);
    } else if (idx == 2) {
      Get.toNamed(AppRoutes.wallet);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    final menuItems = [
      (
        icon: Icons.calendar_today_outlined,
        label: 'My Orders',
        onTap: () => Get.toNamed(AppRoutes.bills),
      ),
      (
        icon: Icons.location_on_outlined,
        label: 'My Addresses',
        onTap: () => showFlipkartLocationSheet(context: context),
      ),
      (
        icon: Icons.favorite_border_rounded,
        label: 'Wishlist',
        onTap: () => Get.toNamed(AppRoutes.wishlist),
      ),
      (
        icon: Icons.family_restroom_rounded,
        label: 'Family Wallet',
        onTap: () => Get.toNamed(AppRoutes.familyWallet),
      ),
      (
        icon: Icons.notifications_active_outlined,
        label: 'Notifications',
        onTap: () => Get.toNamed(AppRoutes.notifications),
      ),
      (
        icon: Icons.notifications_none_rounded,
        label: 'Reminders',
        onTap: () => Get.toNamed(AppRoutes.reminders),
      ),
      (
        icon: Icons.help_outline_rounded,
        label: 'Help & Support',
        onTap: () => Get.toNamed(AppRoutes.merchantHelpSupport),
      ),
      (
        icon: Icons.description_outlined,
        label: 'Terms of Use',
        onTap: () => Get.toNamed(AppRoutes.termsOfUse),
      ),
      (
        icon: Icons.privacy_tip_outlined,
        label: 'Privacy Policy',
        onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
      ),
      (
        icon: Icons.info_outline_rounded,
        label: 'About Discount India',
        onTap: () => showAboutDialog(
          context: context,
          applicationName: 'Discount India',
          applicationVersion: '1.0.0',
          applicationLegalese: 'Smart Local Savings & Price Comparison',
        ),
      ),
      (
        icon: Icons.logout_rounded,
        label: 'Logout',
        onTap: controller.logout,
      ),
    ];

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 3,
        onTap: _handleNavTap,
      ),
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              8,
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
                    'Profile',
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
            child: RefreshIndicator(
              onRefresh: controller.loadProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(18),
                  6,
                  Responsive.w(18),
                  Responsive.h(24),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      children: [
                        // 2. User Profile Info Row
                        Obx(
                          () => Row(
                            children: [
                              GestureDetector(
                                onTap: () => _pickAndUploadAvatar(
                                  context,
                                  controller,
                                ),
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 44,
                                      backgroundColor: const Color(0xFFFFD6D9),
                                      child: controller.isUploadingPic.value
                                          ? const CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: _primaryRed,
                                            )
                                          : (controller
                                                  .avatarUrl.value.isNotEmpty
                                              ? AppNetworkImage(
                                                  imageUrl: controller
                                                      .avatarUrl.value,
                                                  fallbackIcon:
                                                      Icons.person_rounded,
                                                  fallbackColor: _navy,
                                                  iconSize: 52,
                                                  width: 88,
                                                  height: 88,
                                                  borderRadius:
                                                      BorderRadius.circular(44),
                                                )
                                              : const Icon(
                                                  Icons.person_rounded,
                                                  size: 52,
                                                  color: _navy,
                                                )),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: _primaryRed,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_rounded,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: Responsive.w(16)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      controller.userName.value,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(21),
                                        fontWeight: FontWeight.w800,
                                        color: _navy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      controller.userSubtitle.value,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(14),
                                        color: const Color(0xFF5A6B7C),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 32,
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            _showEditProfileSheet(
                                          context,
                                          controller,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFE3F0FF),
                                          foregroundColor:
                                              const Color(0xFF1967D2),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: Text(
                                          'Edit Profile',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(12.5),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(18)),

                        // 3. Soft Blush-Red Wallet Balance Card
                        Obx(
                          () => Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.w(16),
                              vertical: Responsive.h(14),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEFF0),
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(18)),
                              border:
                                  Border.all(color: const Color(0xFFF6C6CA)),
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 24,
                                  backgroundColor: _primaryRed,
                                  child: Icon(
                                    Icons.account_balance_wallet_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                                SizedBox(width: Responsive.w(14)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Wallet Balance',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          color: _navy,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        controller.walletBalance.value,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(21),
                                          fontWeight: FontWeight.w900,
                                          color: _navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Get.toNamed(AppRoutes.wallet),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: Text(
                                    'Add Money',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: Responsive.h(16)),

                        // 4. Menu List Card
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(Responsive.r(20)),
                            boxShadow: [
                              BoxShadow(
                                color: _navy.withValues(alpha: 0.06),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: menuItems.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              indent: 56,
                              color: Color(0xFFEDF1F5),
                            ),
                            itemBuilder: (context, index) {
                              final item = menuItems[index];
                              return Material(
                                color: Colors.transparent,
                                child: ListTile(
                                  onTap: item.onTap,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 2,
                                  ),
                                  leading: Icon(
                                    item.icon,
                                    color: _navy,
                                    size: 22,
                                  ),
                                  title: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w700,
                                      color: _navy,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFF8C9AA8),
                                  ),
                                ),
                              );
                            },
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

  Future<void> _pickAndUploadAvatar(
    BuildContext context,
    ProfileController controller,
  ) async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: _navy),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: _navy),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (picked == null) return;
    final ok = await controller.uploadProfilePic(picked.path);
    Get.snackbar(
      ok ? 'Updated' : 'Upload Failed',
      ok
          ? 'Profile picture updated!'
          : 'Could not upload profile picture.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showEditProfileSheet(
    BuildContext context,
    ProfileController controller,
  ) {
    final nameCtrl = TextEditingController(text: controller.userName.value);
    final emailCtrl = TextEditingController(text: controller.userEmail.value);
    final phoneCtrl = TextEditingController(text: controller.userPhone.value);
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
              'Edit Profile',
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
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final ok = await controller.updateProfile(
                    name: nameCtrl.text,
                    email: emailCtrl.text,
                    phone: phoneCtrl.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  Get.snackbar(
                    ok ? 'Saved' : 'Update Failed',
                    ok
                        ? 'Profile updated successfully.'
                        : 'Could not update profile. Please try again.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
