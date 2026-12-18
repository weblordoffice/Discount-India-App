// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/core/bindings/initial_binding.dart';
import 'app/core/constants/storage_keys.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/utils/responsive.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/smooth_transition.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(StorageKeys.boxName);
  runApp(const DiscountIndiaApp());
}

class DiscountIndiaApp extends StatelessWidget {
  final String? initialRoute;

  const DiscountIndiaApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Responsive.designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      ensureScreenSize: true,
      builder: (context, _) {
        return GetMaterialApp(
          title: 'Discount India',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,
          initialBinding: InitialBinding(),
          initialRoute: initialRoute ?? AppPages.initial,
          getPages: AppPages.routes,
          defaultTransition: Transition.cupertino,
          customTransition: SmoothSlideFadeTransition(),
          transitionDuration: AppPages.defaultTransitionDuration,
          popGesture: true,
          opaqueRoute: true,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            final clampedScale =
                mediaQuery.textScaler.scale(1.0).clamp(0.85, 1.25);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(clampedScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
