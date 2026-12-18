// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';

/// Clean responsive screen for feature routes using the shared app background
/// and bottom navigation bar.
class ModulePlaceholderView extends StatelessWidget {
  final String title;
  final String endpointSummary;
  final int bottomNavIndex;

  const ModulePlaceholderView({
    super.key,
    required this.title,
    required this.endpointSummary,
    this.bottomNavIndex = 0,
  });

  void _handleNavTap(int idx) {
    if (idx == 0) {
      Get.offAllNamed(AppRoutes.home);
    } else if (idx == 1) {
      Get.toNamed(AppRoutes.stores);
    } else if (idx == 2 && bottomNavIndex != 2) {
      Get.toNamed(AppRoutes.wallet);
    } else if (idx == 3) {
      Get.toNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
      appBar: AppBar(
        backgroundColor: Colors.white.withValues(alpha: 0.92),
        title: Text(title),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: bottomNavIndex,
        onTap: _handleNavTap,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: Responsive.h(20)),
        child: ResponsiveContainer(
          maxWidth: 680,
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(Responsive.w(18)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge,
                  ),
                  SizedBox(height: Responsive.h(8)),
                  Text(
                    'Configured API endpoints:\n$endpointSummary',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
