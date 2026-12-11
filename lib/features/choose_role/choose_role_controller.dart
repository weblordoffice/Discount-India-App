import 'package:get/get.dart';

import '../../core/utils/custom_snackbar.dart';

/// Handles role selection actions on the Choose Your Role screen.
class ChooseRoleController extends GetxController {
  final RxString selectedRole = ''.obs;

  void selectCustomer() {
    selectedRole.value = 'customer';
    CustomSnackbar.info(
      'Continuing as Customer — Shop, Compare & Earn Cashback.',
      title: 'Customer Selected',
    );
  }

  void selectMerchant() {
    selectedRole.value = 'merchant';
    CustomSnackbar.success(
      'Continuing as Merchant — Manage Your Store & Grow Business.',
      title: 'Merchant Selected',
    );
  }

  void loginAsAdmin() {
    selectedRole.value = 'admin';
    CustomSnackbar.warning(
      'Admin login portal will open next.',
      title: 'Admin Login',
    );
  }
}
