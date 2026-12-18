
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://discount.webvisionsoftech.tech';
  static const String apiPrefix = '/api/v1';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  // ---------------------------------------------------------------------------
  // Module 05: System Diagnostics & Health Probes
  // ---------------------------------------------------------------------------
  static const String health = '$apiPrefix/health';
  static const String root = '/';

  // ---------------------------------------------------------------------------
  // Module 06: Authentication & User Profiles
  // ---------------------------------------------------------------------------
  static const String sendEmailOtp = '$apiPrefix/auth/email-otp/send';
  static const String verifyEmailOtp = '$apiPrefix/auth/email-otp/verify';
  static const String sendSmsOtp = '$apiPrefix/auth/send-otp';
  static const String verifySmsOtp = '$apiPrefix/auth/verify-otp';
  static const String register = '$apiPrefix/auth/register';
  static const String login = '$apiPrefix/auth/login';
  static const String me = '$apiPrefix/auth/me';
  static const String authProfile = '$apiPrefix/auth/profile';
  static const String authProfilePic = '$apiPrefix/auth/profile-pic';

  // ---------------------------------------------------------------------------
  // Module 07: Geo-Shopping & Nearby Store Discovery
  // ---------------------------------------------------------------------------
  static const String nearbyStores = '$apiPrefix/stores/nearby';
  static String storeQr(String storeId) => '$apiPrefix/stores/$storeId/qr';

  // ---------------------------------------------------------------------------
  // Module 08: Master Product Catalog & Barcode Scanner
  // ---------------------------------------------------------------------------
  static const String products = '$apiPrefix/products';
  static String productByBarcode(String barcode) =>
      '$apiPrefix/products/barcode/$barcode';
  static const String productCategories = '$apiPrefix/products/categories';

  // ---------------------------------------------------------------------------
  // Module 09: Price Comparison & AI Recommendation Engine
  // ---------------------------------------------------------------------------
  static const String compareProduct = '$apiPrefix/compare/product';
  static const String aiAssistant = '$apiPrefix/compare/ai-assistant';

  // ---------------------------------------------------------------------------
  // Module 10: Smart 3-Store Shopping List Comparison
  // ---------------------------------------------------------------------------
  static const String shoppingLists = '$apiPrefix/shopping-lists';
  static const String compareShoppingListAdhoc =
      '$apiPrefix/shopping-lists/compare-adhoc';
  static String reserveShoppingList(String listId) =>
      '$apiPrefix/shopping-lists/$listId/reserve';

  // ---------------------------------------------------------------------------
  // Module 11: Offline Billing & Instant Cashback Ledger
  // ---------------------------------------------------------------------------
  static const String bills = '$apiPrefix/bills';
  static String billReceipt(String billNumber) =>
      '$apiPrefix/bills/receipt/$billNumber';

  // ---------------------------------------------------------------------------
  // Module 12: Digital Wallet, Bank Details & Automated Payouts
  // ---------------------------------------------------------------------------
  static const String wallet = '$apiPrefix/wallet';
  static const String walletTransactions = '$apiPrefix/wallet/transactions';
  static const String walletBankDetails = '$apiPrefix/wallet/bank-details';
  static const String walletUpi = '$apiPrefix/wallet/upi';
  static const String walletWithdraw = '$apiPrefix/wallet/withdraw';

  // ---------------------------------------------------------------------------
  // Module 13: Shared Family Wallet Pool
  // ---------------------------------------------------------------------------
  static const String familyWallet = '$apiPrefix/wallet/family';
  static const String familyMembers = '$apiPrefix/wallet/family/members';
  static String familyMemberById(String memberId) =>
      '$apiPrefix/wallet/family/members/$memberId';
  static const String familyWalletTransfer = '$apiPrefix/wallet/family/transfer';

  // ---------------------------------------------------------------------------
  // Module 14: Auto Restock Reminders
  // ---------------------------------------------------------------------------
  static const String reminders = '$apiPrefix/reminders';
  static String reminderRestocked(String reminderId) =>
      '$apiPrefix/reminders/$reminderId/restocked';

  // ---------------------------------------------------------------------------
  // Module 15: Wishlist & Verified Product Reviews
  // ---------------------------------------------------------------------------
  static String productWishlist(String productId) =>
      '$apiPrefix/products/$productId/wishlist';
  static const String wishlist = '$apiPrefix/products/wishlist';
  static String productReviews(String productId) =>
      '$apiPrefix/products/$productId/reviews';

  // ---------------------------------------------------------------------------
  // Module 16: Merchant Analytics & Delivery Dispatch
  // ---------------------------------------------------------------------------
  static const String merchantAnalytics = '$apiPrefix/stores/merchant/analytics';
  static const String merchantMyStore = '$apiPrefix/stores/merchant/my-store';
  static const String merchantUploadStoreImage =
      '$apiPrefix/stores/merchant/upload-image';
  static String storeUploadImage(String storeId) =>
      '$apiPrefix/stores/$storeId/upload-image';
  static const String storeSubscription = '$apiPrefix/stores/subscription';
  static String billDeliveryStatus(String billId) =>
      '$apiPrefix/bills/$billId/delivery-status';

  // ---------------------------------------------------------------------------
  // Module 17: Local Store Advertisements & Banners
  // ---------------------------------------------------------------------------
  static const String ads = '$apiPrefix/ads';
  static const String activeAds = '$apiPrefix/ads/active';
  static String adClick(String adId) => '$apiPrefix/ads/$adId/click';
  static const String banners = '$apiPrefix/banners';
  static String bannerClick(String bannerId) => '$apiPrefix/banners/$bannerId/click';

  // ---------------------------------------------------------------------------
  // Module 18: Online Affiliate Deals & Festival Events
  // ---------------------------------------------------------------------------
  static const String affiliateDeals = '$apiPrefix/affiliate/deals';
  static const String affiliateFestivals = '$apiPrefix/affiliate/festivals';

  // ---------------------------------------------------------------------------
  // Module 19: Payment Gateway (Razorpay) & Wallet Top-Up
  // ---------------------------------------------------------------------------
  static const String paymentsConfig = '$apiPrefix/payments/config';
  static const String paymentsCreateOrder = '$apiPrefix/payments/create-order';
  static const String paymentsVerify = '$apiPrefix/payments/verify';
  static const String paymentsHistory = '$apiPrefix/payments/history';

  // ---------------------------------------------------------------------------
  // Module 21: In-App Notifications & Push (FCM) Device Tokens
  // ---------------------------------------------------------------------------
  static const String notifications = '$apiPrefix/notifications';
  static String notificationById(String id) => '$apiPrefix/notifications/$id';
  static const String notificationsClearAll = '$apiPrefix/notifications/clear-all';
  static String notificationRead(String id) => '$apiPrefix/notifications/$id/read';
  static const String notificationsReadAll = '$apiPrefix/notifications/read-all';
  static const String notificationsTest = '$apiPrefix/notifications/test';
  static const String notificationsRegisterToken =
      '$apiPrefix/notifications/register-token';
  static const String notificationsUnregisterToken =
      '$apiPrefix/notifications/unregister-token';
  static const String razorpayFallbackTestKeyId = 'rzp_test_UCEAdHwJSiapIv';
}
