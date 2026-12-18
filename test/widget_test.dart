// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:discountindia/app/core/constants/api_constants.dart';
import 'package:discountindia/app/core/constants/storage_keys.dart';
import 'package:discountindia/app/core/services/permission_service.dart';
import 'package:discountindia/app/core/widgets/otp_bottom_sheet.dart';
import 'package:discountindia/app/modules/affiliate/affiliate_controller.dart';
import 'package:discountindia/app/modules/bills/bills_controller.dart';
import 'package:discountindia/app/modules/home/home_controller.dart';
import 'package:discountindia/app/modules/merchant/merchant_billing_controller.dart';
import 'package:discountindia/app/modules/merchant/merchant_inventory_controller.dart';
import 'package:discountindia/app/modules/merchant/merchant_orders_controller.dart';
import 'package:discountindia/app/modules/notifications/notifications_controller.dart';
import 'package:discountindia/app/modules/products/products_controller.dart';
import 'package:discountindia/app/modules/reminders/reminders_controller.dart';
import 'package:discountindia/app/modules/shopping_lists/shopping_list_controller.dart';
import 'package:discountindia/app/modules/stores/nearby_stores_view.dart';
import 'package:discountindia/app/modules/stores/stores_controller.dart';
import 'package:discountindia/app/modules/wallet/wallet_controller.dart';
import 'package:discountindia/app/modules/wishlist/wishlist_controller.dart';
import 'package:discountindia/app/routes/app_pages.dart';
import 'package:discountindia/app/routes/app_routes.dart';
import 'package:discountindia/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const geolocatorChannel = MethodChannel(
    'flutter.baseflow.com/geolocator',
  );

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (methodCall) async {
      return '.';
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, (methodCall) async {
      if (methodCall.method == 'checkPermissionStatus') {
        return 1;
      }
      if (methodCall.method == 'requestPermissions') {
        final ids = (methodCall.arguments as List<dynamic>? ?? const []);
        return <int, int>{for (final id in ids) id as int: 1};
      }
      if (methodCall.method == 'openAppSettings') {
        return true;
      }
      return 1;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(geolocatorChannel, (methodCall) async {
      if (methodCall.method == 'isLocationServiceEnabled') {
        return false;
      }
      if (methodCall.method == 'checkPermission' ||
          methodCall.method == 'requestPermission') {
        return 2; // whileInUse
      }
      return null;
    });
    await GetStorage.init(StorageKeys.boxName);
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Customer Home boots and navigates to Stores -> Detail -> QR & Products', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    expect(find.text('Popular Deals'), findsOneWidget);
    expect(find.text('No Deals Available'), findsOneWidget);
    expect(find.text('Nearby Stores'), findsOneWidget);

    // Seed a Home deal and verify tapping it passes product data to ProductDetail
    final homeCtrl = Get.find<HomeController>();
    homeCtrl.popularDeals.assignAll([
      {
        'id': 'prod_1',
        'name': 'Organic Honey 500g',
        'weight': '500g',
        'description': 'Pure forest honey',
        'price': '₹299',
        'mrp': '₹350',
        'off': '15% OFF',
        'imageUrl': '',
        'icon': Icons.local_grocery_store_rounded,
        'color': const Color(0xFFFFB300),
      },
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Organic Honey 500g'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.productDetail);
    expect(find.text('Pure forest honey'), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nearby Stores'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.stores);
    final storesCtrl = Get.find<StoresController>();
    storesCtrl.stores.assignAll(const [
      StoreModel(
        id: 'store_freshmart',
        name: 'FreshMart Supermarket',
        distance: '1.2 km',
        rating: 4.5,
        reviews: '12k reviews',
        discount: '10% OFF',
        address: '123 MG Road, Bengaluru',
        hours: '8:00 AM - 11:00 PM',
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('FreshMart Supermarket'), findsOneWidget);

    await tester.tap(find.text('FreshMart Supermarket'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.storeDetail);
    expect(find.text('View Store QR / Check-in'), findsOneWidget);

    await tester.ensureVisible(find.text('View Store QR / Check-in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Store QR / Check-in'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.storeQr);
    expect(find.text('Scan Successful!'), findsOneWidget);

    expect(ApiConstants.health, '/api/v1/health');
    expect(
      AppPages.routes.any((page) => page.name.contains('admin')),
      isFalse,
    );
  });

  testWidgets('Responsive layout renders without overflow on compact & tablet', (
      WidgetTester tester,
      ) async {
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();
    expect(find.text('Popular Deals'), findsOneWidget);

    tester.view.physicalSize = const Size(900, 1200);
    await tester.pumpAndSettle();
    expect(find.text('Popular Deals'), findsOneWidget);
  });

  testWidgets(
    'Splash -> ChooseRole -> Login -> Register flow works for Customer & Merchant',
        (WidgetTester tester) async {
      await tester.pumpWidget(const DiscountIndiaApp());
      await tester.pump(const Duration(milliseconds: 200));

      expect(Get.currentRoute, AppRoutes.splash);
      expect(find.text('India'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 3600));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.chooseRole);
      expect(find.text('Welcome to Discount India'), findsOneWidget);

      await tester.tap(find.text('Merchant').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
      expect(find.text('Login to Discount India'), findsOneWidget);
      expect(find.text('+91'), findsOneWidget);
      expect(find.text('Send OTP'), findsOneWidget);

      Get.toNamed(
        AppRoutes.register,
        arguments: {'phoneNumber': '9876543210', 'role': 'merchant'},
      );
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.register);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Register & Continue'), findsOneWidget);
    },
  );

  testWidgets('OTP bottom sheet renders 6 boxes and Verify button', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showOtpBottomSheet(
                context: context,
                phoneNumber: '9876543210',
                onVerified: (_) => null,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Verify OTP'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.text('Verify & Continue'), findsOneWidget);
  });

  testWidgets('Categories -> ProductDetail -> Compare & Reviews + Scanner work', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.categories);
    Get.find<ProductsController>().categories.assignAll([
      {
        'title': 'Electronics',
        'imageUrl': '',
        'icon': Icons.headphones_rounded,
        'color': const Color(0xFF1565C0),
      },
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Electronics'), findsOneWidget);

    Get.toNamed(
      AppRoutes.productDetail,
      arguments: {
        'id': 'prod_milk',
        'name': 'Amul Taaza Milk 500ml',
        'weight': '500ml',
        'price': '₹32',
        'mrp': '₹36',
        'off': '11% OFF',
      },
    );
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.productDetail);
    expect(find.text('Amul Taaza Milk 500ml'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.compare);
    expect(find.text('Best Price Found!'), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('(12k reviews)'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.productReviews);
    expect(find.text('Customer Reviews (12K)'), findsOneWidget);

    Get.toNamed(AppRoutes.barcodeScanner);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(Get.currentRoute, AppRoutes.barcodeScanner);
    expect(find.text('Scan Barcode'), findsOneWidget);
  });

  testWidgets('Wishlist, ShoppingList, 3-Store Compare, Reservation & AI Assistant render', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.wishlist);
    expect(find.text('My Wishlist'), findsOneWidget);

    Get.toNamed(AppRoutes.shoppingLists);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.shoppingLists);
    expect(find.text('Shopping List'), findsOneWidget);

    Get.toNamed(AppRoutes.threeStoreComparison);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.threeStoreComparison);
    expect(find.text('3-Store Comparison'), findsOneWidget);

    Get.find<ShoppingListController>().comparedStores.assignAll([
      {'id': 's1', 'name': 'Reliance Smart', 'price': '₹24,990', 'isBest': true},
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best Deal'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.reservation);
    expect(find.text('Confirm Reservation'), findsOneWidget);

    Get.toNamed(AppRoutes.aiAssistant);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.aiAssistant);
    expect(find.text('How can I help you today?'), findsOneWidget);
  });

  testWidgets('Wallet -> BankDetails -> BillHistory -> DigitalReceipt -> DeliveryTracking render', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.wallet);
    expect(find.text('My Wallet'), findsOneWidget);

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.withdrawMoney);
    expect(find.text('Withdraw Now'), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    Get.toNamed(AppRoutes.upiSetup);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.upiSetup);
    expect(find.text('UNIFIED PAYMENTS INTERFACE'), findsOneWidget);

    Get.back<void>();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send Money'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.familyWallet);
    expect(find.text('Share Savings with Family'), findsOneWidget);

    await tester.tap(find.text('Add Family Member'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.addFamilyMember);
    expect(find.text('Send Invitation'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Priya Sharma');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.pumpAndSettle();

    final sendInviteBtn = find.text('Send Invitation');
    await tester.ensureVisible(sendInviteBtn);
    await tester.pumpAndSettle();
    await tester.tap(sendInviteBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.familyWallet);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.transferFamilyWallet);
    expect(find.text('Transfer Now'), findsOneWidget);

    Get.toNamed(AppRoutes.bankDetails);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.bankDetails);
    expect(find.text('Bank Details'), findsOneWidget);

    Get.offAllNamed(AppRoutes.wallet);
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.bills);
    expect(find.text('Bill History'), findsOneWidget);

    Get.find<BillsController>().bills.assignAll([
      {
        'store': 'FreshMart Supermarket',
        'amount': '₹752',
        'date': '12 Dec 2026',
        'status': 'Paid',
        'category': 'Completed',
        'icon': Icons.eco_rounded,
        'color': const Color(0xFF2E7D32),
        'billNo': '#FM20261212345',
        'items': '3 Items',
      },
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.digitalReceipt);
    expect(find.text('Payment Successful!'), findsOneWidget);

    Get.toNamed(AppRoutes.deliveryTracking);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.deliveryTracking);
    expect(find.text('Your order is on the way!'), findsOneWidget);
  });

  testWidgets('Profile -> Reminders -> AddReminder -> Affiliate -> Festival -> Notifications', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.profile);
    expect(find.text('Edit Profile'), findsOneWidget);

    await tester.ensureVisible(find.text('Reminders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.reminders);
    expect(find.text('No reminders found'), findsOneWidget);

    await tester.ensureVisible(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.addReminder);
    expect(find.text('Save Reminder'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Reminder'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.reminders);

    Get.toNamed(AppRoutes.affiliate);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.affiliate);
    expect(find.text('Affiliate Deals'), findsOneWidget);

    await tester.tap(find.byTooltip('Festival Offers'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.festivalOffers);
    expect(find.text('Diwali Special'), findsOneWidget);

    Get.toNamed(AppRoutes.notifications);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.notifications);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('Merchant onboarding, dashboard, and analytics flow renders', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.chooseRole),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Merchant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.login);

    final signUpText = find.textContaining('Sign Up', findRichText: true);
    await tester.ensureVisible(signUpText);
    await tester.tap(signUpText);
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.storeRegistration);
    expect(find.text('Store Registration'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Gupta General Store',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Amit Gupta',
    );

    final dropdown = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries & Supermarket').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(2),
      '9876543210',
    );
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'MG Road, Bengaluru 560001',
    );

    final registerBtn = find.text('Register Store');
    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.merchantDashboard);
    expect(find.text('Welcome, Amit Gupta'), findsOneWidget);
    expect(find.text("Today's Sales"), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.merchantAnalytics);
    expect(find.text('Sales Analytics'), findsOneWidget);
    expect(find.text('Revenue Trend'), findsOneWidget);
  });

  testWidgets('Merchant billing, QR scanner, bill history, and store QR work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.merchantDashboard),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Bill'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.createBill);
    expect(find.text('Create Bill'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(Get.currentRoute, AppRoutes.customerQrScanner);
    expect(find.text('Scan Customer QR'), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.createBill);

    Get.find<MerchantBillingController>().addProductItem(
      name: 'Test Item',
      price: 100,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate Bill'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.billSuccess);
    expect(find.text('Bill Generated Successfully!'), findsOneWidget);

    final viewReceiptBtn = find.text('View Receipt');
    await tester.ensureVisible(viewReceiptBtn);
    await tester.tap(viewReceiptBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantBills);
    expect(find.text('Bill History'), findsOneWidget);

    Get.toNamed(AppRoutes.myStoreQr);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.myStoreQr);
    expect(find.text('My Store QR'), findsOneWidget);
  });

  testWidgets('Merchant store profile, inventory, and delivery orders work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.merchantDashboard),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantProfile);
    expect(find.text('Store Details'), findsOneWidget);

    await tester.tap(find.text('Store Details'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.storeProfile);
    expect(find.text('Store Profile'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantProfile);

    await tester.ensureVisible(find.text('Help & Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantHelpSupport);
    expect(find.text("We're Here to Help!"), findsOneWidget);

    Get.offAllNamed(AppRoutes.merchantDashboard);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantNotifications);
    expect(find.text('Notifications'), findsOneWidget);

    Get.offAllNamed(AppRoutes.merchantDashboard);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload Products'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.inventory);
    expect(find.text('Inventory'), findsOneWidget);

    Get.find<MerchantInventoryController>().products.assignAll([
      {
        'id': 'prod_milk',
        'name': 'Amul Milk (500ml)',
        'price': 32,
        'stock': 20,
      },
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amul Milk (500ml)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(Get.currentRoute, AppRoutes.barcodePriceUpdate);
    expect(find.text('Scan Barcode'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '34');
    await tester.pump();
    await tester.tap(find.text('Update Price').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.inventory);
    expect(find.text('₹34'), findsOneWidget);

    Get.toNamed(AppRoutes.deliveryOrders);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.deliveryOrders);
    expect(find.text('Delivery Orders'), findsOneWidget);

    Get.find<MerchantOrdersController>().orders.assignAll([
      {
        'id': '#D1002',
        'customer': 'Rahul Sharma',
        'totalAmount': 540,
        'status': 'Pending',
        'deliveryStatus': 'Pending',
      },
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('#D1002'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantOrderDetails);
    expect(find.text('Order Details'), findsOneWidget);

    final updateStatusBtn = find.text('Update Status').last;
    await tester.ensureVisible(updateStatusBtn);
    await tester.tap(updateStatusBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.deliveryOrders);
  });

  testWidgets('Merchant reservations, ad campaigns, ledger, and withdraw work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.merchantDashboard),
    );
    await tester.pumpAndSettle();

    final reservationsCard = find.text('Reservations');
    await tester.ensureVisible(reservationsCard);
    await tester.tap(reservationsCard);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantReservations);
    expect(find.text('Reservations'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    Get.toNamed(AppRoutes.createAdCampaign);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.createAdCampaign);
    expect(find.text('Create Ad Campaign'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Weekend Sale');
    await tester.enterText(find.byType(TextField).at(1), 'Flat 20% OFF');
    await tester.pumpAndSettle();

    final createBtn = find.text('Create Campaign');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.adCampaigns);
    expect(find.text('Ad Campaigns'), findsOneWidget);

    Get.toNamed(AppRoutes.settlementLedger);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.settlementLedger);
    expect(find.text('Settlement Ledger'), findsOneWidget);

    final withdrawBtn = find.text('Withdraw Money').first;
    await tester.ensureVisible(withdrawBtn);
    await tester.tap(withdrawBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantWithdraw);
    expect(find.text('Withdraw Money'), findsOneWidget);
  });

  testWidgets('Terms of Use and Privacy Policy work for Customer & Merchant', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // 1. Customer Profile -> Terms of Use -> Privacy Policy
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.profile),
    );
    await tester.pumpAndSettle();

    final termsTile = find.text('Terms of Use');
    await tester.ensureVisible(termsTile);
    await tester.tap(termsTile);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.termsOfUse);
    expect(find.text('Terms of Use'), findsWidgets);

    await tester.tap(find.text('Merchant').first);
    await tester.pumpAndSettle();
    expect(find.text('4. Merchant Store & Billing Rules'), findsOneWidget);

    final readPrivacyBtn = find.text('Read Privacy Policy');
    await tester.ensureVisible(readPrivacyBtn);
    await tester.tap(readPrivacyBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.privacyPolicy);
    expect(find.text('Privacy Policy'), findsOneWidget);

    // 2. Merchant Help & Support -> Terms & Conditions
    Get.toNamed(AppRoutes.merchantHelpSupport);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.merchantHelpSupport);

    final merchantTerms = find.text('Terms & Conditions');
    await tester.ensureVisible(merchantTerms);
    await tester.tap(merchantTerms);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.termsOfUse);
  });

  testWidgets('PermissionService is registered in InitialBinding', (
      tester,
      ) async {
    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    expect(Get.isRegistered<PermissionService>(), isTrue);
    final permissions = Get.find<PermissionService>();
    final result = await permissions.requestEssentialPermissions();
    expect(
      result.keys,
      containsAll(['location', 'camera', 'photos', 'notifications']),
    );
  });

  testWidgets('Login supports Mobile OTP & Email OTP mode toggle', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.login),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mobile OTP'), findsOneWidget);
    expect(find.text('Email OTP'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);

    await tester.tap(find.text('Email OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);

    await tester.tap(find.text('Mobile OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Mobile Number'), findsOneWidget);
  });

  testWidgets('Home city picker and NearbyStores radius & empty state work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.home),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bengaluru'));
    await tester.pumpAndSettle();
    expect(find.text('Select Delivery Location'), findsOneWidget);
    expect(find.text('Use Current Location'), findsOneWidget);
    expect(find.text('Enter 6-digit Pincode'), findsOneWidget);

    await tester.tap(find.text('Mumbai'));
    await tester.pumpAndSettle();
    expect(find.text('Mumbai Central'), findsOneWidget);

    await tester.tap(find.text('Nearby Stores'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.stores);
    expect(find.text('25km'), findsOneWidget);
    expect(find.text('No matching stores found'), findsOneWidget);

    Get.find<StoresController>().stores.assignAll(const [
      StoreModel(
        id: 'store_1',
        name: 'FreshMart Supermarket',
        distance: '1.2 km',
        rating: 4.5,
        reviews: '12k reviews',
        discount: '10% OFF',
        address: 'MG Road',
        hours: '8 AM - 10 PM',
      ),
    ]);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'NoSuchStoreXYZ');
    await tester.pumpAndSettle();
    expect(find.text('No matching stores found'), findsOneWidget);

    final resetBtn = find.text('Reset Filter');
    await tester.ensureVisible(resetBtn);
    await tester.tap(resetBtn);
    await tester.pumpAndSettle();
    expect(Get.find<StoresController>().selectedRadiusKm.value, 25.0);
  });

  testWidgets('Section 3: Categories, Products, Detail, Reviews & Barcode work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.categories),
    );
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    final prodCtrl = Get.find<ProductsController>();
    prodCtrl.categories.assignAll([
      {
        'title': 'Groceries',
        'imageUrl': '',
        'icon': Icons.shopping_basket_rounded,
        'color': const Color(0xFFEF6C00),
      },
    ]);
    prodCtrl.products.assignAll([
      {
        'id': 'prod_atta',
        'name': 'Aashirvaad Atta',
        'weight': '5 kg',
        'description': 'Whole wheat chakki atta',
        'price': '₹275',
        'mrp': '₹300',
        'off': '8% OFF',
        'category': 'Groceries',
        'imageUrl': '',
        'color': const Color(0xFFD84315),
      },
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.products);
    prodCtrl.products.assignAll([
      {
        'id': 'prod_atta',
        'name': 'Aashirvaad Atta',
        'weight': '5 kg',
        'description': 'Whole wheat chakki atta',
        'price': '₹275',
        'mrp': '₹300',
        'off': '8% OFF',
        'category': 'Groceries',
        'imageUrl': '',
        'color': const Color(0xFFD84315),
      },
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aashirvaad Atta'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.productDetail);
    expect(find.text('Aashirvaad Atta'), findsAtLeastNWidgets(1));
    expect(find.text('Whole wheat chakki atta'), findsOneWidget);

    await tester.tap(find.text('(12k reviews)'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.productReviews);

    await tester.tap(find.text('Write a Review'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'Super fresh quality!',
    );
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();
  });

  testWidgets('Section 4: Compare, AI Assistant, ShoppingList & Reservation work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.compare),
    );
    await tester.pumpAndSettle();
    expect(find.text('Price Comparison'), findsOneWidget);

    final aiCard = find.byIcon(Icons.smart_toy_rounded);
    await tester.ensureVisible(aiCard);
    await tester.tap(aiCard);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.aiAssistant);
    await tester.tap(find.text('Best deals nearby?'));
    await tester.pumpAndSettle();
    expect(find.text('Best deals nearby?'), findsOneWidget);

    Get.toNamed(AppRoutes.shoppingLists);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.shoppingLists);

    final shopCtrl = Get.find<ShoppingListController>();
    shopCtrl.comparedStores.assignAll([
      {'id': 's1', 'name': 'Reliance Smart', 'price': '₹24,990', 'isBest': true},
    ]);
    shopCtrl.reservationStores.assignAll([
      {'id': 's1', 'name': 'Reliance Smart', 'distance': '2.5 km'},
    ]);

    final saveBtn = find.text('Save List');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.threeStoreComparison);
    expect(find.text('3-Store Comparison'), findsOneWidget);

    shopCtrl.comparedStores.assignAll([
      {'id': 's1', 'name': 'Reliance Smart', 'price': '₹24,990', 'isBest': true},
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best Deal'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.reservation);
    expect(find.text('Reservation'), findsOneWidget);

    final confirmBtn = find.text('Confirm Reservation');
    await tester.ensureVisible(confirmBtn);
    expect(find.text('Reserved for 2 hours'), findsOneWidget);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();
  });

  testWidgets('Section 5: BillHistory, DigitalReceipt & DeliveryTracking work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.bills),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bill History'), findsOneWidget);
    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();
    expect(find.text('No bills found'), findsOneWidget);

    Get.find<BillsController>().bills.assignAll([
      {
        'store': 'FreshMart Supermarket',
        'amount': '₹752',
        'date': '12 Dec 2026',
        'status': 'Paid',
        'category': 'Completed',
        'icon': Icons.eco_rounded,
        'color': const Color(0xFF2E7D32),
        'billNo': '#FM20261212345',
        'items': '3 Items',
      },
    ]);
    await tester.tap(find.text('Show All Bills'));
    await tester.pumpAndSettle();
    expect(find.text('FreshMart Supermarket'), findsOneWidget);

    await tester.tap(find.text('View').first);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.digitalReceipt);
    expect(find.text('Digital Receipt'), findsOneWidget);

    final trackBtn = find.text('Track Order Delivery');
    await tester.ensureVisible(trackBtn);
    await tester.tap(trackBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.deliveryTracking);
    expect(find.text('Delivery Tracking'), findsOneWidget);
    expect(find.text('Your order is on the way!'), findsOneWidget);
  });

  testWidgets('Section 6: Wallet, Withdraw, FamilyWallet & AddMember work', (
      tester,
      ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const DiscountIndiaApp(initialRoute: AppRoutes.wallet),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Wallet'), findsOneWidget);
    final walletCtrl = Get.find<WalletController>();
    walletCtrl.balance.value = 2750.0;
    walletCtrl.bankName.value = 'HDFC Bank';
    walletCtrl.maskedAccount.value = '**** **** 1234';
    await tester.pumpAndSettle();
    expect(find.text('₹2,750'), findsOneWidget);

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.withdrawMoney);

    final withdrawBtn = find.text('Withdraw Now');
    await tester.ensureVisible(withdrawBtn);
    await tester.tap(withdrawBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('₹2,250'), findsOneWidget);

    await tester.tap(find.text('Send Money'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.familyWallet);

    await tester.tap(find.text('Add Family Member'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.addFamilyMember);

    await tester.enterText(find.byType(TextFormField).at(0), 'Priya Sharma');
    await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
    await tester.pumpAndSettle();

    final sendInviteBtn = find.text('Send Invitation');
    await tester.ensureVisible(sendInviteBtn);
    await tester.tap(sendInviteBtn);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.familyWallet);
  });

  testWidgets('Section 7 Wishlist, Reminders, Offers, Notifications & Profile',
          (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 740));
        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
          Get.reset();
        });

        await tester.pumpWidget(
          const DiscountIndiaApp(initialRoute: AppRoutes.wishlist),
        );
        await tester.pumpAndSettle();
        expect(find.text('My Wishlist'), findsOneWidget);
        expect(find.text('Your wishlist is empty'), findsOneWidget);

        Get.find<WishlistController>().items.assignAll([
          {
            'id': 'w1',
            'name': 'iPhone 16',
            'price': '₹79,900',
            'imageUrl': '',
            'icon': Icons.phone_iphone_rounded,
            'color': const Color(0xFF3F51B5),
          },
        ]);
        await tester.pumpAndSettle();
        expect(find.text('iPhone 16'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Your wishlist is empty'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        Get.toNamed(AppRoutes.reminders);
        await tester.pumpAndSettle();
        expect(find.text('Reminders'), findsOneWidget);
        expect(find.text('No reminders found'), findsOneWidget);

        Get.find<RemindersController>().reminders.assignAll([
          {
            'id': 'r1',
            'title': 'Milk (500ml)',
            'subtitle': 'Restock when quantity falls below 2',
            'date': 'Every 7 Days',
            'active': true,
            'icon': Icons.local_drink_rounded,
            'color': const Color(0xFF1976D2),
          },
        ]);
        await tester.pumpAndSettle();
        expect(find.text('Milk (500ml)'), findsOneWidget);

        final addReminderBtn = find.text('Add Reminder');
        await tester.ensureVisible(addReminderBtn);
        await tester.tap(addReminderBtn);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.addReminder);

        final saveReminderBtn = find.text('Save Reminder');
        await tester.ensureVisible(saveReminderBtn);
        await tester.tap(saveReminderBtn);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.reminders);

        Get.toNamed(AppRoutes.affiliate);
        await tester.pumpAndSettle();
        expect(find.text('Affiliate Deals'), findsOneWidget);
        expect(find.text('No affiliate deals available'), findsOneWidget);

        Get.find<AffiliateController>().partners.assignAll([
          {
            'name': 'Flipkart',
            'offer': 'Flat ₹500 OFF',
            'sub': 'on Fashion',
            'valid': 'Valid till: 31 Dec 2026',
            'earn': 'Earn 5%',
            'badge': 'f',
            'imageUrl': '',
            'color': const Color(0xFFFFC107),
          },
        ]);
        await tester.pumpAndSettle();
        expect(find.text('Flipkart'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.celebration_rounded));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.festivalOffers);
        expect(find.text('Festival Offers'), findsOneWidget);
        expect(find.text('No festival offers right now'), findsOneWidget);

        Get.toNamed(AppRoutes.notifications);
        await tester.pumpAndSettle();
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('No notifications'), findsOneWidget);

        Get.find<NotificationsController>().notifications.assignAll([
          {
            'title': 'Weekend Special Offer',
            'sub': 'Get 15% OFF',
            'time': '1d ago',
            'type': 'Offers',
            'read': false,
            'icon': Icons.card_giftcard_rounded,
            'color': const Color(0xFF7B1FA2),
          },
        ]);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Offers (1)'));
        await tester.pumpAndSettle();
        expect(find.text('Weekend Special Offer'), findsOneWidget);

        Get.toNamed(AppRoutes.profile);
        await tester.pumpAndSettle();
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Wallet Balance'), findsOneWidget);
      });
}
