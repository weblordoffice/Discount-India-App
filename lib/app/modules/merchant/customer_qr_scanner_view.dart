import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/services/permission_service.dart';
import '../../core/utils/responsive.dart';

/// Merchant QR scanner screen to scan a customer's Discount India QR code.
class CustomerQrScannerScreen extends StatefulWidget {
  const CustomerQrScannerScreen({super.key});

  @override
  State<CustomerQrScannerScreen> createState() =>
      _CustomerQrScannerScreenState();
}

class _CustomerQrScannerScreenState extends State<CustomerQrScannerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laserController;
  MobileScannerController? _cameraController;
  bool _torchOn = false;
  bool _isHandlingScan = false;
  bool _cameraAllowed = true;
  int _cameraAttempt = 0;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  Future<void> _startCamera() async {
    if (!_cameraSupported) return;
    var granted = true;
    if (Get.isRegistered<PermissionService>()) {
      granted = await Get.find<PermissionService>().requestCameraPermission();
    }
    if (!mounted) return;
    if (!granted) {
      setState(() {
        _cameraAllowed = false;
        _cameraController = null;
      });
      return;
    }
    await _cameraController?.dispose();
    if (!mounted) return;
    setState(() {
      _cameraAllowed = true;
      _cameraAttempt++;
      _cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _startCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _laserController.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    if (_cameraController == null) return;
    try {
      await _cameraController?.toggleTorch();
      if (mounted) setState(() => _torchOn = !_torchOn);
    } catch (_) {}
  }

  void _onQrDetected(String code) {
    if (_isHandlingScan || code.trim().isEmpty) return;
    _isHandlingScan = true;
    try {
      _cameraController?.stop();
    } catch (_) {}
    Get.back<Map<String, dynamic>>(result: {'qr': code.trim()});
  }

  Widget _qrFallback({String? message, VoidCallback? onRetry}) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.qr_code_2_rounded,
              size: message == null ? Responsive.w(170) : Responsive.w(70),
              color: Colors.black,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              if (onRetry != null)
                TextButton(onPressed: onRetry, child: const Text('Retry Camera')),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161D26),
      body: Column(
        children: [
          // 1. White Top Header
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(12),
                  vertical: Responsive.h(8),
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
                        'Scan Customer QR',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(19.5),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleTorch,
                      icon: Icon(
                        _torchOn
                            ? Icons.flashlight_on_rounded
                            : Icons.flashlight_off_rounded,
                        color: _torchOn ? _primaryRed : _navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Camera Viewfinder Area
          Expanded(
            flex: 6,
            child: Center(
              child: SizedBox(
                width: Responsive.w(250),
                height: Responsive.w(250),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: Responsive.w(220),
                        height: Responsive.w(220),
                        child: _cameraController != null && _cameraAllowed
                            ? MobileScanner(
                                key: ValueKey(_cameraAttempt),
                                controller: _cameraController,
                                onDetect: (capture) {
                                  for (final b in capture.barcodes) {
                                    final val =
                                        b.rawValue ?? b.displayValue;
                                    if (val != null && val.isNotEmpty) {
                                      _onQrDetected(val);
                                      break;
                                    }
                                  }
                                },
                                errorBuilder: (_, error) => _qrFallback(
                                  message:
                                      'Camera unavailable. Enter mobile number below or retry.',
                                  onRetry: _startCamera,
                                ),
                              )
                            : _qrFallback(
                                message: _cameraAllowed
                                    ? null
                                    : 'Camera permission denied. Enter mobile number below.',
                                onRetry: _cameraAllowed ? null : _startCamera,
                              ),
                      ),
                    ),
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _QrCornerBracketsPainter(color: _primaryRed),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _laserController,
                      builder: (_, _) {
                        final boxSize = Responsive.w(250);
                        final top = 24 + (_laserController.value * (boxSize - 52));
                        return Positioned(
                          top: top,
                          left: 16,
                          right: 16,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E676),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF00E676,
                                  ).withValues(alpha: 0.8),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Bottom White Instruction Panel with Torch Toggle
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              Responsive.w(22),
              Responsive.h(18),
              Responsive.w(22),
              Responsive.h(20),
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _toggleTorch,
                    child: Container(
                      width: Responsive.w(54),
                      height: Responsive.w(54),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _torchOn ? _primaryRed : const Color(0xFF37474F),
                        border: Border.all(
                          color: const Color(0xFFFFB74D),
                          width: 2.5,
                        ),
                      ),
                      child: Icon(
                        _torchOn
                            ? Icons.flashlight_on_rounded
                            : Icons.flashlight_off_rounded,
                        color: Colors.white,
                        size: Responsive.sp(25),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.h(8)),
                  Text(
                    _torchOn ? 'Torch ON' : 'Torch ON / OFF',
                    style: TextStyle(
                      fontSize: Responsive.sp(13.5),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5A6B7C),
                    ),
                  ),
                  SizedBox(height: Responsive.h(12)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Scan Customer QR',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(19),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                      ),
                      SizedBox(width: Responsive.w(8)),
                      Icon(
                        Icons.card_giftcard_rounded,
                        color: _green,
                        size: Responsive.sp(22),
                      ),
                    ],
                  ),
                  SizedBox(height: Responsive.h(4)),
                  Text(
                    'for Billing & Cashback',
                    style: TextStyle(
                      fontSize: Responsive.sp(14.5),
                      color: const Color(0xFF5A6B7C),
                    ),
                  ),
                  SizedBox(height: Responsive.h(12)),
                  TextButton(
                    onPressed: () => Get.back<Map<String, dynamic>>(
                      result: {'manual': true},
                    ),
                    child: Text(
                      'Or Enter Customer Mobile Number →',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.sp(13.5),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1976D2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrCornerBracketsPainter extends CustomPainter {
  final Color color;

  const _QrCornerBracketsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    const r = 14.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(len, 0),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, len),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h - len)
        ..lineTo(0, h - r)
        ..quadraticBezierTo(0, h, r, h)
        ..lineTo(len, h),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, h)
        ..lineTo(w - r, h)
        ..quadraticBezierTo(w, h, w, h - r)
        ..lineTo(w, h - len),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
