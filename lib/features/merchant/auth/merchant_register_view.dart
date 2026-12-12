import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import 'merchant_login_view.dart';

/// Screen 3 (Merchant): Store Registration (Green & Gradient Green Theme).
class MerchantRegisterView extends StatefulWidget {
  const MerchantRegisterView({super.key});

  @override
  State<MerchantRegisterView> createState() => _MerchantRegisterViewState();
}

class _MerchantRegisterViewState extends State<MerchantRegisterView> {
  String _category = 'Supermarket & Grocery';

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Store Registration',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(r.horizontalPadding),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: r.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.merchantCardStart,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.store_mall_directory_rounded,
                      color: AppColors.merchantGreen,
                      size: 42,
                    ),
                  ),
                ),
                SizedBox(height: r.h(12)),
                Text(
                  'Register Your Store',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(20),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(20)),

                const CustomTextField(
                  hintText: 'Store Name',
                  prefixIcon: Icon(
                    Icons.storefront_outlined,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
                SizedBox(height: r.h(12)),
                const CustomTextField(
                  hintText: 'Owner Name',
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
                SizedBox(height: r.h(12)),
                const CustomTextField(
                  hintText: 'Mobile Number',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icon(
                    Icons.phone_outlined,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
                SizedBox(height: r.h(12)),
                const CustomTextField(
                  hintText: 'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
                SizedBox(height: r.h(12)),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      items: const [
                        'Supermarket & Grocery',
                        'Pharmacy & Health',
                        'Electronics & Gadgets',
                        'Fashion & Lifestyle',
                      ]
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.grid_view_rounded,
                                    color: AppColors.textMuted,
                                    size: 19,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      e,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                ),
                SizedBox(height: r.h(12)),

                const CustomTextField(
                  hintText: 'Store Address',
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
                SizedBox(height: r.h(22)),

                CustomButton(
                  label: 'Register',
                  gradient: merchantGreenGradient,
                  onPressed: () {
                    CustomSnackbar.success(
                      'Store registered! Please verify your OTP.',
                      title: 'Registration Complete',
                    );
                    Get.toNamed(AppRoutes.merchantOtp);
                  },
                ),
                SizedBox(height: r.h(14)),
                Text(
                  'By registering, you agree to our Terms & Conditions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.sp(11.5),
                    color: AppColors.textMuted,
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
