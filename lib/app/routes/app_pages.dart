import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../modules/affiliate/affiliate_deals_view.dart';
import '../modules/affiliate/festival_offers_view.dart';
import '../modules/bills/bill_history_view.dart';
import '../modules/bills/delivery_tracking_view.dart';
import '../modules/bills/digital_receipt_view.dart';
import '../modules/choose_role/choose_role_view.dart';
import '../modules/compare/ai_assistant_view.dart';
import '../modules/compare/price_comparison_view.dart';
import '../modules/home/home_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/legal/privacy_policy_view.dart';
import '../modules/legal/terms_of_use_view.dart';
import '../modules/login/login_binding.dart';
import '../modules/login/login_view.dart';
import '../modules/notifications/notifications_view.dart';
import '../modules/products/barcode_scanner_view.dart';
import '../modules/products/categories_view.dart';
import '../modules/products/product_detail_view.dart';
import '../modules/products/product_search_view.dart';
import '../modules/products/reviews_view.dart';
import '../modules/merchant/ad_campaigns_view.dart';
import '../modules/merchant/barcode_price_update_view.dart';
import '../modules/merchant/bill_success_view.dart';
import '../modules/merchant/create_ad_campaign_view.dart';
import '../modules/merchant/create_bill_view.dart';
import '../modules/merchant/customer_qr_scanner_view.dart';
import '../modules/merchant/delivery_orders_view.dart';
import '../modules/merchant/inventory_view.dart';
import '../modules/merchant/merchant_analytics_view.dart';
import '../modules/merchant/merchant_bill_history_view.dart';
import '../modules/merchant/merchant_dashboard_view.dart';
import '../modules/merchant/merchant_help_support_view.dart';
import '../modules/merchant/merchant_notifications_view.dart';
import '../modules/merchant/merchant_order_details_view.dart';
import '../modules/merchant/merchant_profile_view.dart';
import '../modules/merchant/merchant_reservations_view.dart';
import '../modules/merchant/merchant_withdraw_view.dart';
import '../modules/merchant/my_store_qr_view.dart';
import '../modules/merchant/settlement_ledger_view.dart';
import '../modules/merchant/store_profile_view.dart';
import '../modules/merchant/store_registration_view.dart';
import '../modules/profile/profile_view.dart';
import '../modules/register/register_binding.dart';
import '../modules/register/register_view.dart';
import '../modules/reminders/add_reminder_view.dart';
import '../modules/reminders/reminders_view.dart';
import '../modules/shopping_lists/reservation_view.dart';
import '../modules/shopping_lists/shopping_list_view.dart';
import '../modules/shopping_lists/three_store_comparison_view.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/splash/splash_view.dart';
import '../modules/stores/nearby_stores_view.dart';
import '../modules/stores/store_detail_view.dart';
import '../modules/stores/store_qr_view.dart';
import '../modules/wallet/add_family_member_view.dart';
import '../modules/wallet/bank_details_view.dart';
import '../modules/wallet/family_wallet_view.dart';
import '../modules/wallet/transfer_family_wallet_view.dart';
import '../modules/wallet/upi_setup_view.dart';
import '../modules/wallet/wallet_view.dart';
import '../modules/wallet/withdraw_money_view.dart';
import '../modules/wishlist/wishlist_view.dart';
import 'app_routes.dart';
import 'smooth_transition.dart';

/// Central GetX route table with custom silky-smooth page transitions.
class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splash;
  static const Duration defaultTransitionDuration = Duration(milliseconds: 320);

  static final _slideFadeTransition = SmoothSlideFadeTransition();
  static final _modalTransition = SmoothModalTransition();

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      customTransition: _slideFadeTransition,
      transitionDuration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.chooseRole,
      page: () => const ChooseRoleScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      customTransition: _modalTransition,
      transitionDuration: const Duration(milliseconds: 340),
      curve: Curves.easeOutQuart,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      binding: RegisterBinding(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.stores,
      page: () => const NearbyStoresScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.storeDetail,
      page: () => const StoreDetailScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.storeQr,
      page: () => const StoreQrScreen(),
      customTransition: _modalTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductSearchScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.barcodeScanner,
      page: () => const BarcodeScannerScreen(),
      customTransition: _modalTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.productReviews,
      page: () => const ReviewsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.compare,
      page: () => const PriceComparisonScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.aiAssistant,
      page: () => const AiAssistantScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.shoppingLists,
      page: () => const ShoppingListScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.threeStoreComparison,
      page: () => const ThreeStoreComparisonScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.reservation,
      page: () => const ReservationScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.bills,
      page: () => const BillHistoryScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.digitalReceipt,
      page: () => const DigitalReceiptScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.deliveryTracking,
      page: () => const DeliveryTrackingScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.wallet,
      page: () => const WalletScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.bankDetails,
      page: () => const BankDetailsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.upiSetup,
      page: () => const UpiSetupScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.withdrawMoney,
      page: () => const WithdrawMoneyScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.familyWallet,
      page: () => const FamilyWalletScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.addFamilyMember,
      page: () => const AddFamilyMemberScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.transferFamilyWallet,
      page: () => const TransferFamilyWalletScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.reminders,
      page: () => const RemindersScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.addReminder,
      page: () => const AddReminderScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.wishlist,
      page: () => const WishlistScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.affiliate,
      page: () => const AffiliateDealsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.festivalOffers,
      page: () => const FestivalOffersScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.storeRegistration,
      page: () => const StoreRegistrationScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantDashboard,
      page: () => const MerchantDashboardScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantAnalytics,
      page: () => const MerchantAnalyticsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.createBill,
      page: () => const CreateBillScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.customerQrScanner,
      page: () => const CustomerQrScannerScreen(),
      customTransition: _modalTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.billSuccess,
      page: () => const BillSuccessScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantBills,
      page: () => const MerchantBillHistoryScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.myStoreQr,
      page: () => const MyStoreQrScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.storeProfile,
      page: () => const StoreProfileScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.inventory,
      page: () => const InventoryScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.barcodePriceUpdate,
      page: () => const BarcodePriceUpdateScreen(),
      customTransition: _modalTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.deliveryOrders,
      page: () => const DeliveryOrdersScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantOrderDetails,
      page: () => const MerchantOrderDetailsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantReservations,
      page: () => const MerchantReservationsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.createAdCampaign,
      page: () => const CreateAdCampaignScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.adCampaigns,
      page: () => const AdCampaignsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.settlementLedger,
      page: () => const SettlementLedgerScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantWithdraw,
      page: () => const MerchantWithdrawScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantNotifications,
      page: () => const MerchantNotificationsScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantProfile,
      page: () => const MerchantProfileScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.merchantHelpSupport,
      page: () => const MerchantHelpSupportScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.termsOfUse,
      page: () => const TermsOfUseScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.privacyPolicy,
      page: () => const PrivacyPolicyScreen(),
      customTransition: _slideFadeTransition,
      transitionDuration: defaultTransitionDuration,
      curve: Curves.easeOutCubic,
    ),
  ];
}
