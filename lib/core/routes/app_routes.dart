/// Named route constants used across GetX navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String chooseRole = '/choose-role';

  // Customer Auth & Onboarding
  static const String customerOnboarding = '/customer/onboarding';
  static const String customerLogin = '/customer/login';
  static const String customerOtp = '/customer/otp';
  static const String customerRegister = '/customer/register';

  // Customer App
  static const String customerMain = '/customer/main';
  static const String storeDetail = '/customer/store-detail';
  static const String storeQr = '/customer/store-qr';
  static const String productSearch = '/customer/products';
  static const String customerBillHistory = '/customer/bill-history';
  static const String customerDigitalReceipt = '/customer/digital-receipt';
  static const String customerDeliveryTracking = '/customer/delivery-tracking';
  static const String customerBankDetails = '/customer/bank-details';
  static const String customerUpiSetup = '/customer/upi-setup';
  static const String customerWithdraw = '/customer/withdraw';
  static const String customerFamilyWallet = '/customer/family-wallet';
  static const String customerAddFamilyMember = '/customer/add-family-member';
  static const String customerTransferFamily = '/customer/transfer-family';
  static const String customerReminders = '/customer/reminders';
  static const String customerAddReminder = '/customer/add-reminder';
  static const String customerAffiliateDeals = '/customer/affiliate-deals';
  static const String customerFestivalOffers = '/customer/festival-offers';
  static const String customerNotifications = '/customer/notifications';

  // Merchant App (Screens 1-10 & 11-20)
  static const String merchantLogin = '/merchant/login';
  static const String merchantOtp = '/merchant/otp';
  static const String merchantRegister = '/merchant/register';
  static const String merchantDashboard = '/merchant/dashboard';
  static const String merchantCreateBill = '/merchant/create-bill';
  static const String merchantCustomerQrScanner = '/merchant/customer-qr-scanner';
  static const String merchantBillSuccess = '/merchant/bill-success';
  static const String merchantBillHistory = '/merchant/bill-history';
  static const String merchantStoreQr = '/merchant/store-qr';
  static const String merchantStoreProfile = '/merchant/store-profile';
  static const String merchantInventory = '/merchant/inventory';
  static const String merchantBarcodeScan = '/merchant/barcode-scan';
  static const String merchantDeliveryOrders = '/merchant/delivery-orders';
  static const String merchantOrderDetail = '/merchant/order-detail';
  static const String merchantReservations = '/merchant/reservations';
  static const String merchantCreateCampaign = '/merchant/create-campaign';
  static const String merchantCampaigns = '/merchant/campaigns';
  static const String merchantLedger = '/merchant/ledger';
  static const String merchantWithdraw = '/merchant/withdraw';
  static const String merchantNotifications = '/merchant/notifications';
  static const String merchantHelpSupport = '/merchant/help-support';
}
