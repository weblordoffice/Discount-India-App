import 'package:get/get.dart';

import 'choose_role_controller.dart';

class ChooseRoleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChooseRoleController>(() => ChooseRoleController());
  }
}
