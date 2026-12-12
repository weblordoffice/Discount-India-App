import 'package:get/get.dart';

import 'customer_login_controller.dart';
import 'customer_otp_controller.dart';
import 'customer_register_controller.dart';

class CustomerLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerLoginController>(() => CustomerLoginController());
  }
}

class CustomerOtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerOtpController>(() => CustomerOtpController());
  }
}

class CustomerRegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerRegisterController>(() => CustomerRegisterController());
  }
}
