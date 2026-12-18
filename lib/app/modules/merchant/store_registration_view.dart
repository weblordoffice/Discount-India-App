// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant store onboarding and registration screen shown after login.
class StoreRegistrationScreen extends StatefulWidget {
  const StoreRegistrationScreen({super.key});

  @override
  State<StoreRegistrationScreen> createState() =>
      _StoreRegistrationScreenState();
}

class _StoreRegistrationScreenState extends State<StoreRegistrationScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final _formKey = GlobalKey<FormState>();
  final _storeNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String? _selectedCategory;
  final List<String> _categories = const [
    'Groceries & Supermarket',
    'Electronics & Mobile',
    'Fashion & Apparel',
    'Pharmacy & Wellness',
    'Restaurant & Cafe',
    'Home & Kitchen',
  ];

  late final MerchantDashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());

    if (_controller.storeName.value.isNotEmpty &&
        _controller.storeName.value != 'My Store') {
      _storeNameCtrl.text = _controller.storeName.value;
    }
    if (_controller.ownerName.value.isNotEmpty &&
        _controller.ownerName.value != 'Merchant') {
      _ownerNameCtrl.text = _controller.ownerName.value;
    }
    if (_controller.storePhone.value.isNotEmpty) {
      _mobileCtrl.text = _controller.storePhone.value.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
    }
    if (_controller.storeEmail.value.isNotEmpty) {
      _emailCtrl.text = _controller.storeEmail.value;
    }
    if (_controller.storeAddress.value.isNotEmpty) {
      _addressCtrl.text = _controller.storeAddress.value;
    }
    if (_categories.contains(_controller.storeCategory.value)) {
      _selectedCategory = _controller.storeCategory.value;
    }

    final args = Get.arguments;
    if (args is Map) {
      final phone = args['phoneNumber']?.toString() ?? '';
      if (phone.isNotEmpty) {
        _mobileCtrl.text = phone.replaceAll(RegExp(r'[^0-9]'), '');
      }
      final name = args['ownerName']?.toString() ?? '';
      if (name.isNotEmpty) {
        _ownerNameCtrl.text = name;
      }
    }
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (_controller.isSaving.value) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ownerName = _ownerNameCtrl.text.trim().isEmpty
        ? 'Merchant'
        : _ownerNameCtrl.text.trim();
    final storeName = _storeNameCtrl.text.trim().isEmpty
        ? 'My Store'
        : _storeNameCtrl.text.trim();

    await _controller.registerStore(
      name: storeName,
      owner: ownerName,
      phone: _mobileCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      category: _selectedCategory ?? 'General',
      address: _addressCtrl.text.trim(),
    );

    Get.offAllNamed(
      AppRoutes.merchantDashboard,
      arguments: {'ownerName': ownerName, 'storeName': storeName},
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.15,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(6),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.sp(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Store Registration',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(48)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(8),
                horizontalPad,
                Responsive.h(32),
              ),
              child: ResponsiveContainer(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: Responsive.w(92),
                            height: Responsive.w(92),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(24),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _navy.withValues(alpha: 0.08),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.storefront_rounded,
                              size: Responsive.sp(52),
                              color: _primaryRed,
                            ),
                          ),
                          const Positioned(
                            right: -8,
                            bottom: -4,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: _primaryRed,
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(16)),
                      Text(
                        'Register your store on Discount India',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(15.5),
                          fontWeight: FontWeight.w700,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(4)),
                      Text(
                        'Reach nearby customers and grow daily sales',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(13),
                          color: const Color(0xFF5A6B7C),
                        ),
                      ),
                      SizedBox(height: Responsive.h(20)),
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _storeNameCtrl,
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Store Name',
                            icon: Icons.store_mall_directory_rounded,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter store name'
                              : null,
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _ownerNameCtrl,
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Owner Full Name',
                            icon: Icons.person_outline_rounded,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter owner name'
                              : null,
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      _buildInputContainer(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: _navy,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Select Store Category',
                            icon: Icons.category_outlined,
                          ),
                          items: _categories
                              .map(
                                (cat) => DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(
                                    cat,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(14),
                                      color: _navy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedCategory = val),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Select category'
                              : null,
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _mobileCtrl,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Business Mobile Number (10 digits)',
                            icon: Icons.phone_android_rounded,
                          ).copyWith(counterText: ''),
                          validator: (v) {
                            final digits = (v ?? '').trim();
                            if (digits.length != 10) {
                              return 'Enter valid 10-digit mobile number';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Business Email (Optional)',
                            icon: Icons.email_outlined,
                          ),
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),
                      _buildInputContainer(
                        child: TextFormField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          textInputAction: TextInputAction.done,
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            color: _navy,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: _plainDecoration(
                            hint: 'Complete Store Address & Pincode',
                            icon: Icons.location_on_outlined,
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter store address'
                              : null,
                        ),
                      ),
                      SizedBox(height: Responsive.h(24)),
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: Obx(
                          () => ElevatedButton(
                            onPressed: _controller.isSaving.value
                                ? null
                                : _onRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 6,
                              shadowColor: _primaryRed.withValues(alpha: 0.35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Responsive.r(16),
                                ),
                              ),
                            ),
                            child: _controller.isSaving.value
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Register Store',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(16.5),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: Responsive.w(8)),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: Responsive.sp(20),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _plainDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: Responsive.sp(13.5),
        fontWeight: FontWeight.w400,
        color: const Color(0xFF8C9AA8),
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF5A6B7C),
        size: Responsive.sp(20),
      ),
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(
        horizontal: Responsive.w(12),
        vertical: Responsive.h(14),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.r(16)),
        border: Border.all(color: const Color(0xFFE3EAF2)),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
