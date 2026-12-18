// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/otp_bottom_sheet.dart';
import '../../routes/app_routes.dart';
import 'login_controller.dart';

typedef LoginScreen = LoginView;

class LoginView extends StatefulWidget {
  final String? role; // 'customer' ya 'merchant'

  const LoginView({super.key, this.role});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  static const Color _navy = Color(0xFF0A2240);
  static const Color _grey = Color(0xFF5A6B7C);
  static const Color _primaryRed = Color(0xFFE30613);

  LoginController get _controller => Get.isRegistered<LoginController>()
      ? Get.find<LoginController>()
      : Get.put(LoginController());

  @override
  void initState() {
    super.initState();
    _controller.setRoleIfProvided(widget.role);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final isEmail = _controller.authMode.value == 'email';
    final identifier = isEmail
        ? _emailController.text.trim()
        : _phoneController.text.trim();
    final error = await _controller.sendOtp(identifier);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: _primaryRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await showOtpBottomSheet(
      context: context,
      phoneNumber: identifier,
      onResend: () => _controller.sendOtp(identifier),
      onVerified: (otp) async {
        final result = await _controller.verifyOtp(
          phone10Digits: identifier,
          otp: otp,
        );
        if (result.error != null) {
          return result.error;
        }
        if (mounted) {
          Navigator.pop(context); // Bottom sheet band karein
        }
        _controller.navigateAfterVerification(
          phone10Digits: isEmail ? '' : identifier,
          needsRegistration: result.needsRegistration,
        );
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.0,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context) + 8,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  maxWidth: 520,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: Responsive.h(16)),

                    // 1. App Logo
                    Image.asset(
                      'assets/images/app_logo.png',
                      height: Responsive.h(150),
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: Responsive.h(22)),

                    // 2. Heading & Subtitle
                    Text(
                      'Login to Discount India',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.sp(25),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: Responsive.h(8)),
                    Text(
                      'Enter your mobile number to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.sp(15),
                        color: _grey,
                      ),
                    ),

                    SizedBox(height: Responsive.h(28)),

                    // 3. White Login Card
                    Container(
                      padding: EdgeInsets.all(Responsive.w(20)),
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
                        child: Obx(() {
                          final isEmail = _controller.authMode.value == 'email';
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F6F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    _modeTab(
                                      label: 'Mobile OTP',
                                      selected: !isEmail,
                                      onTap: () =>
                                          _controller.setAuthMode('phone'),
                                    ),
                                    _modeTab(
                                      label: 'Email OTP',
                                      selected: isEmail,
                                      onTap: () =>
                                          _controller.setAuthMode('email'),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: Responsive.h(14)),
                              Text(
                                isEmail ? 'Email Address' : 'Mobile Number',
                                style: TextStyle(
                                  fontSize: Responsive.sp(14.5),
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                              SizedBox(height: Responsive.h(10)),

                              if (isEmail)
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15.5),
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter your email address',
                                    hintStyle: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF8C9AA8),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF3F6F9),
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                      color: _navy,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: Responsive.h(16),
                                      horizontal: Responsive.w(14),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDCE3EA),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDCE3EA),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: _primaryRed,
                                        width: 1.6,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    final email = (value ?? '').trim();
                                    if (!email.contains('@') ||
                                        !email.contains('.')) {
                                      return 'Please enter a valid email address';
                                    }
                                    return null;
                                  },
                                )
                              else
                                // Phone Input with +91 Prefix
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16),
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    hintText: 'Enter 10-digit mobile number',
                                    hintStyle: TextStyle(
                                      fontSize: Responsive.sp(14.5),
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF8C9AA8),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF3F6F9),
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: Responsive.h(16),
                                      horizontal: Responsive.w(14),
                                    ),
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.only(
                                        left: Responsive.w(14),
                                        right: Responsive.w(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '🇮🇳',
                                            style: TextStyle(
                                              fontSize: Responsive.sp(20),
                                            ),
                                          ),
                                          SizedBox(width: Responsive.w(6)),
                                          Text(
                                            '+91',
                                            style: TextStyle(
                                              fontSize: Responsive.sp(15.5),
                                              fontWeight: FontWeight.w700,
                                              color: _navy,
                                            ),
                                          ),
                                          SizedBox(width: Responsive.w(10)),
                                          Container(
                                            height: 22,
                                            width: 1.2,
                                            color: const Color(0xFFD0D7DE),
                                          ),
                                        ],
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDCE3EA),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDCE3EA),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.r(12),
                                      ),
                                      borderSide: const BorderSide(
                                        color: _primaryRed,
                                        width: 1.6,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().length != 10) {
                                      return 'Please enter a valid 10-digit number';
                                    }
                                    return null;
                                  },
                                ),

                            SizedBox(height: Responsive.h(18)),

                            // Send OTP Button
                            SizedBox(
                              width: double.infinity,
                              height: Responsive.h(52),
                              child: ElevatedButton(
                                onPressed: _controller.isSendingOtp.value
                                    ? null
                                    : _onSendOtp,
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
                                child: _controller.isSendingOtp.value
                                    ? SizedBox(
                                        width: Responsive.w(20),
                                        height: Responsive.w(20),
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Send OTP',
                                            style: TextStyle(
                                              fontSize: Responsive.sp(16.5),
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

                            SizedBox(height: Responsive.h(14)),

                            // Don't have an account? Sign Up
                            Center(
                              child: GestureDetector(
                                onTap: () => Get.toNamed(
                                  _controller.selectedRole.value == 'merchant'
                                      ? AppRoutes.storeRegistration
                                      : AppRoutes.register,
                                  arguments: {
                                    'phoneNumber': _phoneController.text.trim(),
                                    'role': _controller.selectedRole.value,
                                  },
                                ),
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      color: _grey,
                                    ),
                                    children: const [
                                      TextSpan(
                                        text: "Don't have an account? ",
                                      ),
                                      TextSpan(
                                        text: 'Sign Up',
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
                        );
                        }),
                      ),
                    ),

                    SizedBox(height: Responsive.h(18)),

                    // 4. Terms & Privacy Footer
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'By continuing, you agree to our ',
                          style: TextStyle(
                            fontSize: Responsive.sp(12.5),
                            color: _grey,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.termsOfUse),
                          child: Text(
                            'Terms of Use',
                            style: TextStyle(
                              fontSize: Responsive.sp(12.5),
                              color: _navy,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        Text(
                          ' & ',
                          style: TextStyle(
                            fontSize: Responsive.sp(12.5),
                            color: _grey,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
                          child: Text(
                            'Privacy Policy',
                            style: TextStyle(
                              fontSize: Responsive.sp(12.5),
                              color: _navy,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.h(120)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _modeTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: Responsive.h(38),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: Responsive.sp(13),
              fontWeight: FontWeight.w700,
              color: selected ? _primaryRed : _grey,
            ),
          ),
        ),
      ),
    );
  }
}
