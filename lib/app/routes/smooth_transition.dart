// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SmoothSlideFadeTransition extends CustomTransition {
  SmoothSlideFadeTransition();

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

    final secondaryCurved = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final incomingSlide = Tween<Offset>(
      begin: const Offset(0.14, 0.0),
      end: Offset.zero,
    ).animate(curved);

    final outgoingParallax = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.05, 0.0),
    ).animate(secondaryCurved);

    return SlideTransition(
      position: outgoingParallax,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: incomingSlide,
          child: child,
        ),
      ),
    );
  }
}

class SmoothModalTransition extends CustomTransition {
  SmoothModalTransition();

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
      curve: curve ?? Curves.easeOutQuart,
      reverseCurve: Curves.easeInCubic,
    );

    final slide = Tween<Offset>(
      begin: const Offset(0.0, 0.06),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }
}
