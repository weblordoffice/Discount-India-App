import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/choose_role/choose_role_binding.dart';
import '../../features/choose_role/choose_role_view.dart';
import '../../features/customer/auth/customer_auth_bindings.dart';
import '../../features/customer/auth/customer_login_view.dart';
import '../../features/customer/auth/customer_onboarding_view.dart';
import '../../features/customer/auth/customer_otp_view.dart';
import '../../features/customer/auth/customer_register_view.dart';
import '../../features/customer/engagement/customer_add_reminder_view.dart';
import '../../features/customer/engagement/customer_affiliate_deals_view.dart';
import '../../features/customer/engagement/customer_festival_offers_view.dart';
import '../../features/customer/engagement/customer_notifications_view.dart';
import '../../features/customer/engagement/customer_reminders_view.dart';
import '../../features/customer/main/customer_main_binding.dart';
import '../../features/customer/main/customer_main_view.dart';
import '../../features/customer/products/product_search_view.dart';
import '../../features/customer/stores/store_detail_view.dart';
import '../../features/customer/stores/store_qr_view.dart';
import '../../features/customer/wallet/customer_add_family_member_view.dart';
import '../../features/customer/wallet/customer_bank_details_view.dart';
import '../../features/customer/wallet/customer_bill_history_view.dart';
import '../../features/customer/wallet/customer_delivery_tracking_view.dart';
import '../../features/customer/wallet/customer_digital_receipt_view.dart';
import '../../features/customer/wallet/customer_family_wallet_view.dart';
import '../../features/customer/wallet/customer_transfer_family_view.dart';
import '../../features/customer/wallet/customer_upi_setup_view.dart';
import '../../features/customer/wallet/customer_withdraw_view.dart';
import '../../features/merchant/auth/merchant_login_view.dart';
import '../../features/merchant/auth/merchant_otp_view.dart';
import '../../features/merchant/auth/merchant_register_view.dart';
import '../../features/merchant/billing/merchant_bill_history_view.dart';
import '../../features/merchant/billing/merchant_bill_success_view.dart';
import '../../features/merchant/billing/merchant_create_bill_view.dart';
import '../../features/merchant/billing/merchant_customer_qr_scanner_view.dart';
import '../../features/merchant/billing/merchant_store_qr_view.dart';
import '../../features/merchant/campaigns/merchant_campaigns_view.dart';
import '../../features/merchant/campaigns/merchant_create_campaign_view.dart';
import '../../features/merchant/dashboard/merchant_dashboard_view.dart';
import '../../features/merchant/engagement/merchant_help_support_view.dart';
import '../../features/merchant/engagement/merchant_notifications_view.dart';
import '../../features/merchant/finance/merchant_ledger_view.dart';
import '../../features/merchant/finance/merchant_withdraw_view.dart';
import '../../features/merchant/inventory/merchant_barcode_scan_view.dart';
import '../../features/merchant/inventory/merchant_inventory_view.dart';
import '../../features/merchant/merchant_binding.dart';
import '../../features/merchant/orders/merchant_delivery_orders_view.dart';
import '../../features/merchant/orders/merchant_order_detail_view.dart';
import '../../features/merchant/reservations/merchant_reservations_view.dart';
import '../../features/merchant/store/merchant_store_profile_view.dart';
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
    GetPage(
      name: AppRoutes.customerOnboarding,
      page: () => const CustomerOnboardingView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerLogin,
      page: () => const CustomerLoginView(),
      binding: CustomerLoginBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerOtp,
      page: () => const CustomerOtpView(),
      binding: CustomerOtpBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerRegister,
      page: () => const CustomerRegisterView(),
      binding: CustomerRegisterBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerMain,
      page: () => const CustomerMainView(),
      binding: CustomerMainBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.storeDetail,
      page: () => const StoreDetailView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.storeQr,
      page: () => const StoreQrView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.productSearch,
      page: () => const ProductSearchView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerBillHistory,
      page: () => const CustomerBillHistoryView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerDigitalReceipt,
      page: () => const CustomerDigitalReceiptView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerDeliveryTracking,
      page: () => const CustomerDeliveryTrackingView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerBankDetails,
      page: () => const CustomerBankDetailsView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerUpiSetup,
      page: () => const CustomerUpiSetupView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerWithdraw,
      page: () => const CustomerWithdrawView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerFamilyWallet,
      page: () => const CustomerFamilyWalletView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerAddFamilyMember,
      page: () => const CustomerAddFamilyMemberView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerTransferFamily,
      page: () => const CustomerTransferFamilyView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerReminders,
      page: () => const CustomerRemindersView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerAddReminder,
      page: () => const CustomerAddReminderView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerAffiliateDeals,
      page: () => const CustomerAffiliateDealsView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerFestivalOffers,
      page: () => const CustomerFestivalOffersView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.customerNotifications,
      page: () => const CustomerNotificationsView(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    // Merchant App (Screens 1-10 & 11-20)
    GetPage(
      name: AppRoutes.merchantLogin,
      page: () => const MerchantLoginView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantOtp,
      page: () => const MerchantOtpView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantRegister,
      page: () => const MerchantRegisterView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantCreateBill,
      page: () => const MerchantCreateBillView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantCustomerQrScanner,
      page: () => const MerchantCustomerQrScannerView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantBillSuccess,
      page: () => const MerchantBillSuccessView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantBillHistory,
      page: () => const MerchantBillHistoryView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantStoreQr,
      page: () => const MerchantStoreQrView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantDashboard,
      page: () => const MerchantDashboardView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantStoreProfile,
      page: () => const MerchantStoreProfileView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantInventory,
      page: () => const MerchantInventoryView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantBarcodeScan,
      page: () => const MerchantBarcodeScanView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantDeliveryOrders,
      page: () => const MerchantDeliveryOrdersView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantOrderDetail,
      page: () => const MerchantOrderDetailView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantReservations,
      page: () => const MerchantReservationsView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantCreateCampaign,
      page: () => const MerchantCreateCampaignView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantCampaigns,
      page: () => const MerchantCampaignsView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantLedger,
      page: () => const MerchantLedgerView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantWithdraw,
      page: () => const MerchantWithdrawView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantNotifications,
      page: () => const MerchantNotificationsView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
    GetPage(
      name: AppRoutes.merchantHelpSupport,
      page: () => const MerchantHelpSupportView(),
      binding: MerchantBinding(),
      customTransition: defaultSmoothTransition,
      transitionDuration: defaultTransitionDuration,
    ),
  ];
}
