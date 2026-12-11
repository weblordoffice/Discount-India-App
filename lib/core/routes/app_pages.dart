import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/choose_role/choose_role_binding.dart';
import '../../features/choose_role/choose_role_view.dart';
import '../../features/splash/splash_binding.dart';
import '../../features/splash/splash_view.dart';
import 'app_routes.dart';

/// Custom smooth fade + subtle upward slide transition for GetX routes.
class SmoothFadeSlideTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve ?? Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Central GetX route registry with smooth default transitions.
abstract final class AppPages {
  static const String initial = AppRoutes.splash;

  static final CustomTransition defaultSmoothTransition =
      SmoothFadeSlideTransition();

  static const Duration defaultTransitionDuration = Duration(milliseconds: 420);

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 350),
    ),
    GetPage(
      name: AppRoutes.chooseRole,
      page: () => const ChooseRoleView(),
      binding: ChooseRoleBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    ),
  ];
}
