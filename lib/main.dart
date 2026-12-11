import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/routes/app_pages.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_responsive.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiscountApp());
}

class DiscountApp extends StatelessWidget {
  const DiscountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Discount App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      customTransition: AppPages.defaultSmoothTransition,
      transitionDuration: AppPages.defaultTransitionDuration,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final deviceScale = AppResponsive.deviceTextScaleForWidth(
          mq.size.width,
        );
        final systemScale = mq.textScaler.scale(1.0).clamp(0.85, 1.25);
        final effectiveScale = (deviceScale * systemScale).clamp(0.85, 1.30);

        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(effectiveScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
