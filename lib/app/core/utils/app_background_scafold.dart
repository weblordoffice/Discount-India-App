// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppBackgroundScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? drawer;
  final bool useSafeArea;
  final bool resizeToAvoidBottomInset;
  final double overlayOpacity;

  const AppBackgroundScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.drawer,
    this.useSafeArea = true,
    this.resizeToAvoidBottomInset = true,
    this.overlayOpacity = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/app_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),

        if (overlayOpacity > 0)
          Positioned.fill(
            child: Container(
              color: const Color(0xFFFFFBF7).withValues(alpha: overlayOpacity),
            ),
          ),

        Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: false,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          appBar: appBar,
          drawer: drawer,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          bottomNavigationBar: bottomNavigationBar,
          body: useSafeArea ? SafeArea(child: body) : body,
        ),
      ],
    );
  }
}
