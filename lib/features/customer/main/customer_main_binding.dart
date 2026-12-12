import 'package:get/get.dart';

import 'customer_main_controller.dart';

class CustomerMainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerMainController>(() => CustomerMainController());
  }
}
