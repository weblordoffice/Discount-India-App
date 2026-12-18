import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/responsive.dart';

Future<void> showOtpBottomSheet({
  required BuildContext context,
  required String phoneNumber,
  required FutureOr<String?> Function(String otp) onVerified,
  Future<void> Function()? onResend,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _OtpBottomSheetContent(
      phoneNumber: phoneNumber,
      onVerified: onVerified,
      onResend: onResend,
    ),
  );
}

class _OtpBottomSheetContent extends StatefulWidget {
  final String phoneNumber;
  final FutureOr<String?> Function(String otp) onVerified;
  final Future<void> Function()? onResend;

  const _OtpBottomSheetContent({
    required this.phoneNumber,
    required this.onVerified,
    this.onResend,
  });

  @override
  State<_OtpBottomSheetContent> createState() => _OtpBottomSheetContentState();
}

class _OtpBottomSheetContentState extends State<_OtpBottomSheetContent> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  int _secondsRemaining = 30;
  String? _errorText;
  bool _isSubmitting = false;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _grey = Color(0xFF5A6B7C);
  static const Color _primaryRed = Color(0xFFE30613);

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else {
        if (mounted) setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _handleResend() async {
    _startTimer();
    if (widget.onResend != null) {
      try {
        await widget.onResend!();
      } catch (e) {
        if (mounted) {
          setState(() => _errorText = e.toString());
        }
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _formattedPhone {
    if (widget.phoneNumber.contains('@')) {
      return widget.phoneNumber;
    }
    if (widget.phoneNumber.length == 10) {
      return '+91 ${widget.phoneNumber.substring(0, 5)} ${widget.phoneNumber.substring(5)}';
    }
    return '+91 ${widget.phoneNumber}';
  }

  void _onDigitChanged(String value, int index) {
    if (_errorText != null) setState(() => _errorText = null);

    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length < 6) {
      setState(() => _errorText = 'Please enter the complete 6-digit OTP');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final error = await widget.onVerified(otp);
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _errorText = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(Responsive.r(28)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/app_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: const Color(0xFFFFFBF7).withValues(alpha: 0.55),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(24),
              Responsive.h(14),
              Responsive.w(24),
              Responsive.h(24) + bottomInset,
            ),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Drag Handle Pill
              Center(
                child: Container(
                  width: Responsive.w(48),
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5DCE3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              SizedBox(height: Responsive.h(22)),

              // Title
              Text(
                'Verify OTP',
                style: TextStyle(
                  fontSize: Responsive.sp(24),
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              SizedBox(height: Responsive.h(8)),

              // Subtitle + Edit Link
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Enter the 6-digit code sent to ',
                    style: TextStyle(
                      fontSize: Responsive.sp(14),
                      color: _grey,
                    ),
                  ),
                  Text(
                    _formattedPhone,
                    style: TextStyle(
                      fontSize: Responsive.sp(14),
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                  SizedBox(width: Responsive.w(8)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: Responsive.w(15),
                          color: _primaryRed,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: Responsive.sp(14),
                            fontWeight: FontWeight.w700,
                            color: _primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: Responsive.h(24)),

              // 6 OTP Input Boxes
              LayoutBuilder(
                builder: (context, constraints) {
                  final boxWidth = ((constraints.maxWidth - 40) / 6)
                      .clamp(38.0, 54.0);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: boxWidth,
                        height: Responsive.h(56),
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          cursorColor: _primaryRed,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            fontSize: Responsive.sp(21),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                          onChanged: (val) => _onDigitChanged(val, index),
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                            filled: true,
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(12)),
                              borderSide: const BorderSide(
                                color: Color(0xFFCED6DF),
                                width: 1.4,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(12)),
                              borderSide: const BorderSide(
                                color: _primaryRed,
                                width: 2.0,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),

              if (_errorText != null) ...[
                SizedBox(height: Responsive.h(10)),
                Text(
                  _errorText!,
                  style: TextStyle(
                    color: _primaryRed,
                    fontSize: Responsive.sp(12.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              SizedBox(height: Responsive.h(20)),

              // Countdown / Resend Row
              Center(
                child: _secondsRemaining > 0
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: Responsive.w(17),
                            color: _grey,
                          ),
                          SizedBox(width: Responsive.w(6)),
                          Text(
                            'Resend OTP in 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              fontSize: Responsive.sp(13.8),
                              color: _grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    : TextButton(
                        onPressed: _isSubmitting ? null : _handleResend,
                        child: Text(
                          'Resend OTP',
                          style: TextStyle(
                            fontSize: Responsive.sp(14.5),
                            fontWeight: FontWeight.w700,
                            color: _primaryRed,
                          ),
                        ),
                      ),
              ),

              SizedBox(height: Responsive.h(16)),

              // Verify & Continue Button
              SizedBox(
                width: double.infinity,
                height: Responsive.h(54),
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: _primaryRed.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Responsive.r(13)),
                    ),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: Responsive.w(20),
                          height: Responsive.w(20),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Verify & Continue',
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
            ],
          ),
        ),
      ),
          ),
        ],
      ),
    );
  }
}
