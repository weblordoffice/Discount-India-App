import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/services/permission_service.dart';
import '../../core/utils/responsive.dart';
import 'merchant_inventory_controller.dart';

/// Merchant barcode scanner screen to quickly update a product's selling price.
class BarcodePriceUpdateScreen extends StatefulWidget {
  final String productName;
  final int currentPrice;

  const BarcodePriceUpdateScreen({
    super.key,
    this.productName = 'Scan or Select Product',
    this.currentPrice = 0,
  });

  @override
  State<BarcodePriceUpdateScreen> createState() =>
      _BarcodePriceUpdateScreenState();
}

class _BarcodePriceUpdateScreenState extends State<BarcodePriceUpdateScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  late final TextEditingController _priceController;
  late final MerchantInventoryController _controller;
  MobileScannerController? _cameraController;
  String? _productId;
  late String _productName;
  late int _currentPrice;
  bool _flashOn = false;
  bool _isHandlingScan = false;
  bool _isLookingUp = false;
  String _scanMessage = '';

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  double _toNum(dynamic val) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString().trim() ?? '') ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantInventoryController>()
        ? Get.find<MerchantInventoryController>()
        : Get.put(MerchantInventoryController());

    final args = Get.arguments;
    if (args is Map) {
      _productId = args['productId']?.toString();
      _productName =
          args['productName']?.toString().trim().isNotEmpty == true
              ? args['productName'].toString()
              : widget.productName;
      _currentPrice = args['currentPrice'] is int
          ? args['currentPrice'] as int
          : widget.currentPrice;
    } else {
      _productName = widget.productName;
      _currentPrice = widget.currentPrice;
    }

    _priceController = TextEditingController(
      text: _currentPrice > 0 ? '$_currentPrice' : '',
    );
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      _cameraController = MobileScannerController(
        detectionSpeed: DetectionSpeed.normal,
      );
    }
    if (Get.isRegistered<PermissionService>()) {
      Get.find<PermissionService>().requestCameraPermission();
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    setState(() => _flashOn = !_flashOn);
    try {
      await _cameraController?.toggleTorch();
    } catch (_) {}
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
          decoration: const InputDecoration(hintText: 'e.g. 8901262150125'),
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
      if (product != null && mounted) {
        final name =
            (product['name'] ?? product['title'] ?? 'Product').toString();
        final price = _toNum(
          product['price'] ?? product['mrp'] ?? product['sellingPrice'],
        );
        setState(() {
          _productId =
              (product['id'] ?? product['_id'] ?? product['productId'])
                  ?.toString();
          _productName = name;
          _currentPrice = price.round();
          _priceController.text = _currentPrice > 0 ? '$_currentPrice' : '';
          _scanMessage = 'Product loaded. Enter the new price.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Loaded $name'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      } else if (mounted) {
        setState(() => _scanMessage = 'No product found for barcode: $code');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No product found for barcode: $code'),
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
      if (mounted) setState(() => _isLookingUp = false);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isHandlingScan = false);
      });
    }
  }

  Future<void> _onUpdatePrice() async {
    final parsed = int.tryParse(_priceController.text.trim());
    if (parsed == null || parsed <= 0) return;
    await _controller.updateProductPrice(
      productId: _productId,
      productName: _productName,
      newPrice: parsed,
    );
    if (!mounted) return;
    Get.back<int>(result: parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101B29),
      body: Column(
        children: [
          // 1. Top Dark Scanner Section
          Expanded(
            flex: 5,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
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
                            color: Colors.white,
                            size: Responsive.sp(20),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Scan Barcode',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                                ? Icons.flashlight_on_rounded
                                : Icons.flashlight_off_rounded,
                            color: _flashOn
                                ? const Color(0xFFFFD600)
                                : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: Responsive.w(250),
                    height: Responsive.h(165),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: Responsive.w(225),
                            height: Responsive.h(125),
                            child: _cameraController != null
                                ? MobileScanner(
                                    controller: _cameraController,
                                    onDetect: (capture) {
                                      for (final b in capture.barcodes) {
                                        final val =
                                            b.rawValue ?? b.displayValue;
                                        if (val != null && val.isNotEmpty) {
                                          _handleBarcode(val);
                                          break;
                                        }
                                      }
                                    },
                                    errorBuilder: (_, _) => Container(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      child: CustomPaint(
                                        painter: _PriceScannerBarcodePainter(),
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    child: CustomPaint(
                                      painter: _PriceScannerBarcodePainter(),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _PriceScannerBracketsPainter(
                              color: _primaryRed,
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _scanController,
                          builder: (_, _) {
                            final height = Responsive.h(165);
                            final y = 20 + (_scanController.value * (height - 44));
                            return Positioned(
                              top: y,
                              left: 14,
                              right: 14,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: _primaryRed,
                                  boxShadow: [
                                    BoxShadow(
                                      color: _primaryRed.withValues(alpha: 0.85),
                                      blurRadius: 10,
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
                  SizedBox(height: Responsive.h(8)),
                  Text(
                    _isLookingUp
                        ? 'Looking up product...'
                        : 'Align barcode within frame',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.sp(14.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_scanMessage.isNotEmpty) ...[
                    SizedBox(height: Responsive.h(4)),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(20),
                      ),
                      child: Text(
                        _scanMessage,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFFFFCC80),
                          fontSize: Responsive.sp(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: Responsive.h(4)),
                  TextButton.icon(
                    onPressed: _openManualBarcodeDialog,
                    icon: const Icon(
                      Icons.keyboard_alt_outlined,
                      color: Colors.white70,
                      size: 16,
                    ),
                    label: Text(
                      'Enter Barcode Manually',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Responsive.sp(12.5),
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white54,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),

          // 2. Bottom White Price Update Sheet
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              Responsive.w(22),
              Responsive.h(12),
              Responsive.w(22),
              Responsive.h(20),
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      margin: EdgeInsets.only(bottom: Responsive.h(16)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5DCE3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: Responsive.w(64),
                        height: Responsive.w(64),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.local_drink_rounded,
                          color: const Color(0xFF1976D2),
                          size: Responsive.sp(36),
                        ),
                      ),
                      SizedBox(width: Responsive.w(14)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Responsive.sp(18),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(4)),
                            Text(
                              'Current Price: ₹$_currentPrice',
                              style: TextStyle(
                                fontSize: Responsive.sp(14.5),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4A5D73),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Responsive.h(18)),
                  Text(
                    'Update Price',
                    style: TextStyle(
                      fontSize: Responsive.sp(15.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  SizedBox(height: Responsive.h(10)),
                  TextField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      fontSize: Responsive.sp(22),
                      fontWeight: FontWeight.w900,
                      color: _navy,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: Container(
                        width: 48,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F6F9),
                          borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          '₹',
                          style: TextStyle(
                            fontSize: Responsive.sp(22),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: Responsive.h(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD0D7DE)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _primaryRed,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.h(18)),
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.h(54),
                    child: ElevatedButton(
                      onPressed: _onUpdatePrice,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _primaryRed.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Responsive.r(14)),
                        ),
                      ),
                      child: Text(
                        'Update Price',
                        style: TextStyle(
                          fontSize: Responsive.sp(17),
                          fontWeight: FontWeight.w800,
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
    );
  }
}

class _PriceScannerBracketsPainter extends CustomPainter {
  final Color color;

  const _PriceScannerBracketsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    const len = 30.0;
    const r = 12.0;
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

class _PriceScannerBarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    const widths = [4, 2, 6, 3, 2, 5, 2, 4, 7, 2, 3, 5, 2, 4, 2, 6, 3, 2, 5, 3];
    double x = 18;
    for (int i = 0; i < widths.length && x < size.width - 18; i++) {
      final w = widths[i].toDouble();
      canvas.drawRect(Rect.fromLTWH(x, 18, w, size.height - 36), paint);
      x += w + (i.isEven ? 5 : 4);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
