import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../core/utils/custom_snackbar.dart';

/// Available roles on the Choose Your Role screen.
enum UserRole { customer, merchant }

/// Handles role selection on the Choose Your Role screen.
///
/// Tapping a card only selects (highlights) it.
/// The Continue button confirms the selected role.
class ChooseRoleController extends GetxController {
  final Rxn<UserRole> selectedRole = Rxn<UserRole>();

  bool get hasSelection => selectedRole.value != null;

  bool isSelected(UserRole role) => selectedRole.value == role;

  void selectRole(UserRole role) {
    selectedRole.value = role;
  }

  void continueWithRole() {
    final role = selectedRole.value;

    if (role == null) {
      CustomSnackbar.warning(
        'Choose Customer or Merchant to continue.',
        title: 'Select a role',
      );
      return;
    }

    switch (role) {
      case UserRole.customer:
        Get.toNamed(AppRoutes.customerOnboarding);
        break;
      case UserRole.merchant:
        Get.toNamed(AppRoutes.merchantLogin);
        break;
    }
  }
}