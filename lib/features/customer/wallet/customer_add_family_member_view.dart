import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../main/customer_main_controller.dart';

/// Screen 29: Add Family Member (Blue Theme).
class CustomerAddFamilyMemberView extends StatefulWidget {
  const CustomerAddFamilyMemberView({super.key});

  @override
  State<CustomerAddFamilyMemberView> createState() =>
      _CustomerAddFamilyMemberViewState();
}

class _CustomerAddFamilyMemberViewState
    extends State<CustomerAddFamilyMemberView> {
  final _nameController = TextEditingController(text: 'Amit Kumar');
  final _phoneController = TextEditingController(text: '+91 98765 12345');

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<CustomerMainController>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Add Family Member',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF5FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                          size: 44,
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: AppColors.primary,
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: r.h(16)),
                Text(
                  'Enter Member Details',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(18),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(22)),

                CustomTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hintText: 'Enter full name',
                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.textMuted,
                  ),
                ),
                SizedBox(height: r.h(14)),

                CustomTextField(
                  controller: _phoneController,
                  label: 'Mobile Number',
                  hintText: '+91 98765 12345',
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
                SizedBox(height: r.h(24)),

                CustomButton(
                  label: 'Send Invitation',
                  onPressed: () {
                    controller.addFamilyMember(
                      _nameController.text.trim(),
                      _phoneController.text.trim(),
                    );
                    Get.back();
                  },
                ),
                SizedBox(height: r.h(18)),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF5FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Invitation will be sent to family member's mobile number",
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
