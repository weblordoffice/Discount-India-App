// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/services/permission_service.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'products_controller.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  MobileScannerController? _cameraController;
  bool _flashOn = false;
  bool _isHandlingScan = false;
  bool _isLookingUp = false;
  String _scanMessage = '';
  bool _cameraAllowed = true;
  int _cameraAttempt = 0;

  static const Color _bgDark = Color(0xFF0B141E);
  static const Color _primaryRed = Color(0xFFE30613);

  ProductsController get _controller => Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : Get.put(ProductsController());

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
        _scanMessage = 'Camera permission is needed to scan barcodes.';
      });
      return;
    }
    await _cameraController?.dispose();
    if (!mounted) return;
    setState(() {
      _cameraAllowed = true;
      _cameraAttempt++;
      _cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
      );
    });
  }

  Future<void> _openManualBarcodeDialog() async {
    final codeController = TextEditingController();
    final barcode = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter Barcode'),
        content: TextField(
          controller: codeController,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.search,
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
          decoration: const InputDecoration(
            hintText: 'e.g. 8901262150125',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, codeController.text.trim()),
            child: const Text('Lookup'),
          ),
        ],
      ),
    );
    codeController.dispose();
    if (barcode == null || barcode.isEmpty) return;
    await _handleBarcode(barcode);
  }

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _startCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null) return;
    try {
      await _cameraController?.toggleTorch();
      if (mounted) setState(() => _flashOn = !_flashOn);
    } catch (_) {}
  }

  Future<void> _handleBarcode(String rawCode) async {
    final code = rawCode.trim();
    if (_isHandlingScan || _isLookingUp || code.isEmpty) return;
    setState(() {
      _isHandlingScan = true;
      _isLookingUp = true;
      _scanMessage = '';
    });
    try {
      final product = await _controller.lookupBarcode(code);
      if (!mounted) return;
      if (product != null) {
        await Get.toNamed(AppRoutes.productDetail, arguments: product);
      } else {
        setState(() => _scanMessage = 'No product found for barcode $code');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No product found for barcode $code'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanMessage = 'Could not look up barcode. Check your connection.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLookingUp = false);
      }
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _isHandlingScan = false);
      });
    }
  }

  Widget _buildCameraFallback({String? message, VoidCallback? onRetry}) {
    return Container(
      color: Colors.white.withValues(alpha: 0.92),
      padding: const EdgeInsets.all(8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message == null)
              CustomPaint(
                size: const Size(200, 120),
                painter: _MockBarcodePainter(),
              )
            else ...[
              const Icon(Icons.no_photography_outlined, color: _primaryRed),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0A2240),
                ),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Retry Camera'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // Top Subtle Tricolor Accent Ribbon
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 46),
              painter: _ScannerTopTricolorPainter(),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SizedBox(height: Responsive.h(12)),

                            // 1. Top Header
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(12),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () => Get.back<void>(),
                                    icon: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white,
                                      size: Responsive.w(20),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Scan Barcode',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(20),
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _toggleFlash,
                                    icon: Icon(
                                      _flashOn
                                          ? Icons.flash_on_rounded
                                          : Icons.flash_off_rounded,
                                      color: _flashOn
                                          ? const Color(0xFFFFD600)
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: Responsive.h(20),
                          ),
                          child: Column(
                            children: [
                              // 2. Barcode Viewfinder Frame with Animated Red Laser
                              SizedBox(
                                width: Responsive.w(280),
                                height: Responsive.h(220),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(
                                        width: Responsive.w(256),
                                        height: Responsive.h(185),
                                        child: _cameraController != null &&
                                                _cameraAllowed
                                            ? MobileScanner(
                                                key: ValueKey(_cameraAttempt),
                                                controller: _cameraController,
                                                onDetect: (capture) {
                                                  for (final b
                                                      in capture.barcodes) {
                                                    final val = b.rawValue ??
                                                        b.displayValue;
                                                    if (val != null &&
                                                        val.isNotEmpty) {
                                                      _handleBarcode(val);
                                                      break;
                                                    }
                                                  }
                                                },
                                                errorBuilder: (_, error) =>
                                                    _buildCameraFallback(
                                                  message:
                                                      'Camera unavailable. Use manual entry or retry.',
                                                  onRetry: _startCamera,
                                                ),
                                              )
                                            : _buildCameraFallback(
                                                message: _cameraAllowed
                                                    ? null
                                                    : 'Camera permission denied. Enter the barcode manually.',
                                                onRetry: _cameraAllowed
                                                    ? null
                                                    : _startCamera,
                                              ),
                                      ),
                                    ),

                                    if (_isLookingUp)
                                      Container(
                                        color: Colors.black
                                            .withValues(alpha: 0.45),
                                        alignment: Alignment.center,
                                        child: const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 26,
                                              height: 26,
                                              child:
                                                  CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Looking up product...',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    // Red Corner Brackets
                                    Positioned.fill(
                                      child: CustomPaint(
                                        painter: _ScannerCornerBracketsPainter(
                                          color: _primaryRed,
                                        ),
                                      ),
                                    ),

                                    // Animated Glowing Red Scan Line
                                    AnimatedBuilder(
                                      animation: _scanController,
                                      builder: (_, _) {
                                        final y =
                                            30 + (_scanController.value * 160);
                                        return Positioned(
                                          top: y,
                                          left: 16,
                                          right: 16,
                                          child: Container(
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: _primaryRed,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: _primaryRed.withValues(
                                                    alpha: 0.85,
                                                  ),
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

                              SizedBox(height: Responsive.h(28)),

                              // 3. Instruction Text
                              Text(
                                'Align barcode within the frame',
                                style: TextStyle(
                                  fontSize: Responsive.sp(15.5),
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              if (_scanMessage.isNotEmpty) ...[
                                SizedBox(height: Responsive.h(6)),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.w(24),
                                  ),
                                  child: Text(
                                    _scanMessage,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(12.5),
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFFFCC80),
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: Responsive.h(12)),
                              TextButton.icon(
                                onPressed: _openManualBarcodeDialog,
                                icon: const Icon(
                                  Icons.keyboard_alt_outlined,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                label: Text(
                                  'Enter Barcode Manually',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Responsive.sp(13.5),
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.white54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Column(
                          children: [
                            // 4. Flash Toggle Pill Button
                            GestureDetector(
                              onTap: _toggleFlash,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(28),
                                  vertical: Responsive.h(14),
                                ),
                                decoration: BoxDecoration(
                                  color: _flashOn
                                      ? _primaryRed
                                      : Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _flashOn
                                          ? Icons.flashlight_on_rounded
                                          : Icons.flashlight_off_rounded,
                                      color: Colors.white,
                                      size: Responsive.w(20),
                                    ),
                                    SizedBox(width: Responsive.w(10)),
                                    Text(
                                      _flashOn
                                          ? 'Flash is ON'
                                          : 'Tap to Turn Flash',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: Responsive.sp(15),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: Responsive.h(22)),

                            // Mini Brand Footer
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/app_logo.png',
                                  height: 22,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Discount India',
                                  style: TextStyle(
                                    color: const Color(0xFFB0BEC5),
                                    fontSize: Responsive.sp(12),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: Responsive.h(16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerCornerBracketsPainter extends CustomPainter {
  final Color color;
  _ScannerCornerBracketsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    const len = 32.0;
    const r = 14.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(len, 0),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, len),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h - len)
        ..lineTo(0, h - r)
        ..quadraticBezierTo(0, h, r, h)
        ..lineTo(len, h),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, h)
        ..lineTo(w - r, h)
        ..quadraticBezierTo(w, h, w, h - r)
        ..lineTo(w, h - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MockBarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final widths = [
      4, 2, 6, 3, 2, 5, 2, 4, 7, 2, 3, 5, 2, 4, 2, 6, 3, 2, 5, 3, 4,
    ];
    double x = 22;
    for (int i = 0; i < widths.length && x < size.width - 22; i++) {
      final w = widths[i].toDouble();
      canvas.drawRect(Rect.fromLTWH(x, 22, w, size.height - 44), paint);
      x += w + (i.isEven ? 5 : 4);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScannerTopTricolorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawPath(
      Path()
        ..lineTo(w, 0)
        ..lineTo(w, 10)
        ..quadraticBezierTo(w * 0.45, 22, 0, 12)
        ..close(),
      Paint()..color = const Color(0xFFFF8C00),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 12)
        ..quadraticBezierTo(w * 0.45, 22, w, 10)
        ..lineTo(w, 18)
        ..quadraticBezierTo(w * 0.45, 30, 0, 20)
        ..close(),
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 20)
        ..quadraticBezierTo(w * 0.45, 30, w, 18)
        ..lineTo(w, 26)
        ..quadraticBezierTo(w * 0.45, 38, 0, 28)
        ..close(),
      Paint()..color = const Color(0xFF138808),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
