import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../data/services/ads_api_service.dart';
import '../../data/services/affiliate_api_service.dart';
import '../../data/services/auth_api_service.dart';
import '../../data/services/banner_api_service.dart';
import '../../data/services/bill_api_service.dart';
import '../../data/services/compare_api_service.dart';
import '../../data/services/health_api_service.dart';
import '../../data/services/notification_api_service.dart';
import '../../data/services/payment_api_service.dart';
import '../../data/services/product_api_service.dart';
import '../../data/services/reminder_api_service.dart';
import '../../data/services/shopping_list_api_service.dart';
import '../../data/services/store_api_service.dart';
import '../../data/services/wallet_api_service.dart';
import '../../modules/notifications/notifications_controller.dart';
import '../../routes/app_routes.dart';
import '../constants/storage_keys.dart';
import '../network/dio_client.dart';
import '../services/location_service.dart';
import '../services/permission_service.dart';
import '../services/push_notification_service.dart';
import '../services/razorpay_service.dart';

/// Registers global permanent dependencies (Storage, DioClient, and API services).
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put<GetStorage>(
      GetStorage(StorageKeys.boxName),
      permanent: true,
    );

    final dioClient = Get.put<DioClient>(
      DioClient(
        storage: storage,
        onUnauthorized: () {
          if (Get.currentRoute != AppRoutes.login) {
            Get.offAllNamed(AppRoutes.login);
          }
        },
      ),
      permanent: true,
    );

    Get.put<PermissionService>(PermissionService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<HealthApiService>(HealthApiService(dioClient), permanent: true);
    Get.put<AuthApiService>(AuthApiService(dioClient, storage), permanent: true);
    Get.put<StoreApiService>(StoreApiService(dioClient), permanent: true);
    Get.put<ProductApiService>(ProductApiService(dioClient), permanent: true);
    Get.put<CompareApiService>(CompareApiService(dioClient), permanent: true);
    Get.put<ShoppingListApiService>(
      ShoppingListApiService(dioClient),
      permanent: true,
    );
    Get.put<BillApiService>(BillApiService(dioClient), permanent: true);
    Get.put<WalletApiService>(WalletApiService(dioClient), permanent: true);
    Get.put<ReminderApiService>(ReminderApiService(dioClient), permanent: true);
    Get.put<AdsApiService>(AdsApiService(dioClient), permanent: true);
    Get.put<BannerApiService>(BannerApiService(dioClient), permanent: true);
    Get.put<PaymentApiService>(PaymentApiService(dioClient), permanent: true);
    Get.put<RazorpayService>(RazorpayService(), permanent: true);
    Get.put<AffiliateApiService>(
      AffiliateApiService(dioClient),
      permanent: true,
    );
    final notificationApi = Get.put<NotificationApiService>(
      NotificationApiService(dioClient),
      permanent: true,
    );
    Get.put<NotificationsController>(
      NotificationsController(),
      permanent: true,
    );
    final pushService = Get.put<PushNotificationService>(
      PushNotificationService(storage, notificationApi),
      permanent: true,
    );
    unawaited(pushService.initialize());
  }
}
