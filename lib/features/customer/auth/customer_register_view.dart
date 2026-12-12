import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../data/customer_mock_data.dart';
import '../widgets/customer_widgets.dart';
import 'customer_register_controller.dart';

/// Screen 5: Register / Profile Setup screen.
class CustomerRegisterView extends GetView<CustomerRegisterController> {
  const CustomerRegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: r.horizontalPadding,
              vertical: r.h(16),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: r.maxContentWidth),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: Get.back,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Center(child: BrandBagLogo(size: 58)),
                    SizedBox(height: r.h(14)),
                    Text(
                      'Create Your Profile',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(25),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: r.h(6)),
                    Text(
                      'Let\'s personalize your experience',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: r.sp(14),
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: r.h(24)),

                    CustomTextField(
                      controller: controller.nameController,
                      label: 'Full Name',
                      hintText: 'Rahul Sharma',
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Enter your name' : null,
                    ),
                    SizedBox(height: r.h(14)),

                    CustomTextField(
                      controller: controller.emailController,
                      label: 'Email Address',
                      hintText: 'rahul@example.com',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Enter your email' : null,
                    ),
                    SizedBox(height: r.h(14)),

                    CustomTextField(
                      controller: controller.mobileController,
                      label: 'Mobile Number',
                      hintText: '+91 98765 43210',
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Enter mobile number' : null,
                    ),
                    SizedBox(height: r.h(14)),

                    Text(
                      'Location',
                      style: TextStyle(
                        fontSize: r.sp(13.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: r.h(8)),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.2,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.selectedLocation.value,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textSecondary,
                            ),
                            items: CustomerMockData.locations
                                .map(
                                  (loc) => DropdownMenuItem(
                                    value: loc,
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 19,
                                          color: AppColors.textMuted,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            loc,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                controller.selectedLocation.value = value;
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: r.h(26)),

                    CustomButton(
                      label: 'Create Account',
                      onPressed: controller.createAccount,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
