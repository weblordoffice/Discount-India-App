import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:appdiscount/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(Get.reset);

  testWidgets('Splash -> Choose Role -> Customer Onboarding -> Login -> Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DiscountApp());

    expect(find.text('Discount App'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Role'), findsOneWidget);

    // Tap Customer card, then tap Continue as Customer -> Onboarding
    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Customer'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started -> Login
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back!'), findsOneWidget);

    // Tap Continue with Google -> Customer Home
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Popular Deals'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Choose Role -> Merchant Login -> OTP -> Dashboard Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DiscountApp());
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Merchant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Merchant'));
    await tester.pumpAndSettle();

    expect(find.text('Login to your merchant account'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('OTP Verification'), findsOneWidget);
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Rahul Kumar'), findsOneWidget);
    expect(find.text('Create Bill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('No overflow on compact phone (320x568)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DiscountApp());
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Role'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('No overflow on tablet (768x1024)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const DiscountApp());
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Role'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
