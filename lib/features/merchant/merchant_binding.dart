import 'package:get/get.dart';

import 'merchant_controller.dart';

class MerchantBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantController>(() => MerchantController(), fenix: true);
  }
}
