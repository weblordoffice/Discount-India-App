import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';

/// Blue shopping bag logo with '%' badge used across Customer auth screens.
class BrandBagLogo extends StatelessWidget {
  const BrandBagLogo({super.key, this.size = 68});

  final double size;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final s = r.w(size);

    return SizedBox(
      width: s,
      height: s,
      child: CustomPaint(painter: _BrandBagPainter()),
    );
  }
}

class _BrandBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Handle arc
    final handlePaint = Paint()
      ..color = const Color(0xFF1D4ED8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.28),
        width: w * 0.36,
        height: h * 0.34,
      ),
      3.1416,
      3.1416,
      false,
      handlePaint,
    );

    // Bag body
    final bagPath = Path()
      ..moveTo(w * 0.16, h * 0.30)
      ..lineTo(w * 0.84, h * 0.30)
      ..lineTo(w * 0.90, h * 0.84)
      ..quadraticBezierTo(w * 0.91, h * 0.94, w * 0.80, h * 0.94)
      ..lineTo(w * 0.20, h * 0.94)
      ..quadraticBezierTo(w * 0.09, h * 0.94, w * 0.10, h * 0.84)
      ..close();

    final bagPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2B67F6), Color(0xFF0A3BCE)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawShadow(bagPath, const Color(0xFF1046D6), 6, false);
    canvas.drawPath(bagPath, bagPaint);

    // '%' symbol inside bag
    final textPainter = TextPainter(
      text: TextSpan(
        text: '%',
        style: TextStyle(
          color: Colors.white,
          fontSize: w * 0.40,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        (w - textPainter.width) / 2,
        h * 0.62 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Interactive 6-digit OTP input boxes with auto-advance and backspace support.
class OtpCodeBoxes extends StatefulWidget {
  const OtpCodeBoxes({
    super.key,
    required this.onChanged,
    this.length = 6,
  });

  final ValueChanged<String> onChanged;
  final int length;

  @override
  State<OtpCodeBoxes> createState() => _OtpCodeBoxesState();
}

class _OtpCodeBoxesState extends State<OtpCodeBoxes> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _notify() {
    widget.onChanged(_controllers.map((c) => c.text).join());
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final boxWidth = r.isCompact ? 42.0 : r.w(48);
    final boxHeight = r.isCompact ? 50.0 : r.h(56);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        return SizedBox(
          width: boxWidth,
          height: boxHeight,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(
              fontSize: r.sp(20),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border, width: 1.3),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border, width: 1.3),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.8,
                ),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < widget.length - 1) {
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
              _notify();
            },
          ),
        );
      }),
    );
  }
}

/// Crisp vector QR code painter for Store Check-in.
class StoreQrCodePainter extends CustomPainter {
  const StoreQrCodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F172A);
    const grid = 21;
    final cell = size.width / grid;

    // Deterministic matrix for a realistic QR look
    bool isFinder(int r, int c) {
      final topLeft = r < 7 && c < 7;
      final topRight = r < 7 && c >= grid - 7;
      final bottomLeft = r >= grid - 7 && c < 7;
      return topLeft || topRight || bottomLeft;
    }

    void drawFinder(int startR, int startC) {
      final outer = Rect.fromLTWH(
        startC * cell,
        startR * cell,
        7 * cell,
        7 * cell,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(outer, Radius.circular(cell * 0.6)),
        paint,
      );

      final innerWhite = Rect.fromLTWH(
        (startC + 1) * cell,
        (startR + 1) * cell,
        5 * cell,
        5 * cell,
      );
      canvas.drawRect(innerWhite, Paint()..color = Colors.white);

      final core = Rect.fromLTWH(
        (startC + 2) * cell,
        (startR + 2) * cell,
        3 * cell,
        3 * cell,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(core, Radius.circular(cell * 0.4)),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(0, grid - 7);
    drawFinder(grid - 7, 0);

    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        if (isFinder(r, c)) continue;
        final hash = (r * 31 + c * 17 + r * c * 7) % 11;
        if (hash < 5 || (r == 6 && c.isEven) || (c == 6 && r.isEven)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                c * cell + cell * 0.08,
                r * cell + cell * 0.08,
                cell * 0.84,
                cell * 0.84,
              ),
              Radius.circular(cell * 0.2),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Styled product pack thumbnail with clean iconography and brand tint.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    required this.name,
    required this.accentColor,
    required this.badgeColor,
    this.size = 56,
  });

  final String name;
  final Color accentColor;
  final Color badgeColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = switch (name.toLowerCase()) {
      final s when s.contains('atta') => Icons.inventory_2_rounded,
      final s when s.contains('salt') => Icons.grain_rounded,
      final s when s.contains('maggi') || s.contains('noodles') =>
        Icons.ramen_dining_rounded,
      final s when s.contains('butter') => Icons.breakfast_dining_rounded,
      final s when s.contains('coffee') || s.contains('nescafe') =>
        Icons.coffee_rounded,
      _ => Icons.shopping_bag_rounded,
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Center(
        child: Icon(icon, color: badgeColor, size: size * 0.50),
      ),
    );
  }
}

/// Styled store thumbnail preview card.
class StoreThumbnail extends StatelessWidget {
  const StoreThumbnail({
    super.key,
    required this.accentColor,
    this.width = 64,
    this.height = 54,
  });

  final Color accentColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.92),
            accentColor.withValues(alpha: 0.72),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            bottom: -6,
            child: Icon(
              Icons.storefront_rounded,
              color: Colors.white.withValues(alpha: 0.22),
              size: 40,
            ),
          ),
          const Center(
            child: Icon(
              Icons.store_mall_directory_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}
