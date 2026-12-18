// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'register_controller.dart';

class RegisterScreen extends StatefulWidget {
  final String? phoneNumber;
  final String? role;

  const RegisterScreen({
    super.key,
    this.phoneNumber,
    this.role,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _referralController = TextEditingController();
  bool _agreeTerms = true;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _grey = Color(0xFF5A6B7C);
  static const Color _primaryRed = Color(0xFFE30613);

  RegisterController get _controller =>
      Get.isRegistered<RegisterController>()
          ? Get.find<RegisterController>()
          : Get.put(RegisterController());

  String get _effectivePhone {
    if (widget.phoneNumber != null && widget.phoneNumber!.isNotEmpty) {
      return widget.phoneNumber!;
    }
    return _controller.phoneNumber.value;
  }

  String get _effectiveRole {
    if (widget.role != null && widget.role!.isNotEmpty) {
      return widget.role!;
    }
    return _controller.role.value;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept Terms & Conditions')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account Created Successfully!'),
        backgroundColor: Color(0xFF138808),
      ),
    );

    await _controller.completeRegistration(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      cityOrPincode: _cityController.text.trim(),
      referralCode: _referralController.text.trim(),
      phone: _effectivePhone,
      userRole: _effectiveRole,
    );
  }

  void _goBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.0,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context) + 6,
              Responsive.h(16),
              Responsive.horizontalPadding(context) + 6,
              Responsive.h(110),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    SizedBox(height: Responsive.h(10)),

                    // 1. Compact Logo
                    Image.asset(
                      'assets/images/app_logo.png',
                      height: Responsive.h(112),
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: Responsive.h(12)),

                    // 2. Title & Subtitle
                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: Responsive.sp(26),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: Responsive.h(4)),
                    Text(
                      'Complete your profile to start saving',
                      style: TextStyle(
                        fontSize: Responsive.sp(14.5),
                        color: _grey,
                      ),
                    ),

                    SizedBox(height: Responsive.h(20)),

                    // 3. White Form Card
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        Responsive.w(18),
                        Responsive.h(20),
                        Responsive.w(18),
                        Responsive.h(18),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Full Name'),
                            _buildTextField(
                              controller: _nameController,
                              hint: 'Enter your full name',
                              icon: Icons.person_outline_rounded,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Enter your name'
                                  : null,
                            ),
                            SizedBox(height: Responsive.h(14)),

                            _buildFieldLabel('Email Address'),
                            _buildTextField(
                              controller: _emailController,
                              hint: 'Enter your email address',
                              icon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || !v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: Responsive.h(14)),

                            _buildFieldLabel('City / Pincode'),
                            _buildTextField(
                              controller: _cityController,
                              hint: 'Enter city or 6-digit pincode',
                              icon: Icons.location_on_outlined,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Enter city or pincode'
                                  : null,
                            ),
                            SizedBox(height: Responsive.h(14)),

                            _buildFieldLabel('Referral Code (Optional)'),
                            _buildTextField(
                              controller: _referralController,
                              hint: 'Enter referral code (optional)',
                              icon: Icons.card_giftcard_rounded,
                            ),
                            SizedBox(height: Responsive.h(14)),

                            // Terms Checkbox
                            Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _agreeTerms,
                                    activeColor: _primaryRed,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    onChanged: (val) => setState(
                                      () => _agreeTerms = val ?? false,
                                    ),
                                  ),
                                ),
                                SizedBox(width: Responsive.w(8)),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        Get.toNamed(AppRoutes.termsOfUse),
                                    child: RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          color: _navy,
                                        ),
                                        children: const [
                                          TextSpan(text: 'I agree to '),
                                          TextSpan(
                                            text: 'Terms & Conditions',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: Responsive.h(18)),

                            // Register & Continue Button
                            Obx(
                              () => SizedBox(
                                width: double.infinity,
                                height: Responsive.h(52),
                                child: ElevatedButton(
                                  onPressed: _controller.isSubmitting.value
                                      ? null
                                      : _onRegister,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryRed,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shadowColor:
                                        _primaryRed.withValues(alpha: 0.35),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                    ),
                                  ),
                                  child: _controller.isSubmitting.value
                                      ? SizedBox(
                                          width: Responsive.w(20),
                                          height: Responsive.w(20),
                                          child:
                                              const CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Register & Continue',
                                              style: TextStyle(
                                                fontSize: Responsive.sp(16),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(width: Responsive.w(8)),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: Responsive.w(20),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),

                            SizedBox(height: Responsive.h(14)),

                            // Already have an account? Sign In
                            Center(
                              child: GestureDetector(
                                onTap: _goBack,
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      color: _grey,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text: 'Already have an account? ',
                                      ),
                                      TextSpan(
                                        text: 'Sign In',
                                        style: TextStyle(
                                          color: _navy,
                                          fontWeight: FontWeight.w800,
                                        ),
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
                  ],
                ),
              ),
            ),
          ),

          // Top-Left Circular Back Button
          Positioned(
            top: 10,
            left: 16,
            child: Material(
              color: Colors.white.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _goBack,
                child: Padding(
                  padding: EdgeInsets.all(Responsive.w(10)),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: _navy,
                    size: Responsive.w(22),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: Responsive.h(6)),
      child: Text(
        label,
        style: TextStyle(
          fontSize: Responsive.sp(13.5),
          fontWeight: FontWeight.w700,
          color: _navy,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: Responsive.sp(14.5), color: _navy),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: Responsive.sp(14),
          color: const Color(0xFF8C9AA8),
        ),
        prefixIcon: Icon(icon, color: _navy, size: Responsive.w(20)),
        contentPadding: EdgeInsets.symmetric(
          vertical: Responsive.h(13),
          horizontal: Responsive.w(12),
        ),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Responsive.r(10)),
          borderSide: const BorderSide(color: Color(0xFFD0D7DE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Responsive.r(10)),
          borderSide: const BorderSide(color: _primaryRed, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Responsive.r(10)),
          borderSide: const BorderSide(color: _primaryRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Responsive.r(10)),
          borderSide: const BorderSide(color: _primaryRed, width: 1.5),
        ),
      ),
    );
  }
}
