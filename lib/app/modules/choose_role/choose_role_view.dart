// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';

enum UserRole { customer, merchant }

class ChooseRoleScreen extends StatefulWidget {
  final void Function(UserRole selectedRole)? onContinue;

  const ChooseRoleScreen({super.key, this.onContinue});

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  UserRole _selectedRole = UserRole.customer;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _subtitleGrey = Color(0xFF5A6B7C);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _unselectedBorder = Color(0xFFDDE4EC);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<GetStorage>()) {
      final savedRole = Get.find<GetStorage>().read<String>(
        StorageKeys.userRole,
      );
      if (savedRole == UserRole.merchant.name) {
        _selectedRole = UserRole.merchant;
      }
    }
  }

  void _handleContinue() {
    if (widget.onContinue != null) {
      widget.onContinue!(_selectedRole);
      return;
    }

    if (Get.isRegistered<GetStorage>()) {
      Get.find<GetStorage>().write(StorageKeys.userRole, _selectedRole.name);
    }

    Get.toNamed(
      AppRoutes.login,
      arguments: {'role': _selectedRole.name},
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

                    // 1. Top Center Brand Logo
                    Image.asset(
                      'assets/images/app_logo.png',
                      height: Responsive.h(155),
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: Responsive.h(22)),

                    // 2. Welcome Heading & Subtitle
                    Text(
                      'Welcome to Discount India',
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
                      'Choose how you want to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.sp(15.5),
                        fontWeight: FontWeight.w400,
                        color: _subtitleGrey,
                      ),
                    ),

                    SizedBox(height: Responsive.h(28)),

                    // 3. Customer Role Card
                    _RoleOptionCard(
                      title: 'Customer',
                      subtitle: 'Explore deals & save more',
                      isSelected: _selectedRole == UserRole.customer,
                      icon: SizedBox(
                        width: Responsive.w(46),
                        height: Responsive.w(46),
                        child: const CustomPaint(
                          painter: _CustomerBagIconPainter(),
                        ),
                      ),
                      onTap: () =>
                          setState(() => _selectedRole = UserRole.customer),
                    ),

                    SizedBox(height: Responsive.h(16)),

                    // 4. Merchant Role Card
                    _RoleOptionCard(
                      title: 'Merchant',
                      subtitle: 'List offers & grow your business',
                      isSelected: _selectedRole == UserRole.merchant,
                      icon: SizedBox(
                        width: Responsive.w(46),
                        height: Responsive.w(46),
                        child: const CustomPaint(
                          painter: _MerchantShopIconPainter(),
                        ),
                      ),
                      onTap: () =>
                          setState(() => _selectedRole = UserRole.merchant),
                    ),

                    SizedBox(height: Responsive.h(28)),

                    // 5. Full-Width Red Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(56),
                      child: ElevatedButton(
                        onPressed: _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          foregroundColor: Colors.white,
                          elevation: 6,
                          shadowColor: _primaryRed.withValues(alpha: 0.35),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              Responsive.r(14),
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: Responsive.sp(18),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            SizedBox(width: Responsive.w(8)),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: Responsive.w(22),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom spacing taaki skyline aur tricolor wave clean dikhein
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
}

// ============================================================================
// REUSABLE ROLE CARD WIDGET
// ============================================================================

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.w(18),
          vertical: Responsive.h(18),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Responsive.r(18)),
          border: Border.all(
            color: isSelected
                ? _ChooseRoleScreenState._primaryRed
                : _ChooseRoleScreenState._unselectedBorder,
            width: isSelected ? 2.2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? _ChooseRoleScreenState._primaryRed.withValues(alpha: 0.12)
                  : const Color(0xFF0A2240).withValues(alpha: 0.06),
              blurRadius: isSelected ? 16 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            icon,
            SizedBox(width: Responsive.w(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: Responsive.sp(19),
                      fontWeight: FontWeight.w800,
                      color: _ChooseRoleScreenState._navy,
                    ),
                  ),
                  SizedBox(height: Responsive.h(3)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: Responsive.sp(13.8),
                      fontWeight: FontWeight.w400,
                      color: _ChooseRoleScreenState._subtitleGrey,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: Responsive.w(12)),
            // Animated Checkmark / Empty Radio Circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: Responsive.w(28),
              height: Responsive.w(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? _ChooseRoleScreenState._primaryRed
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? _ChooseRoleScreenState._primaryRed
                      : const Color(0xFFC4CFD9),
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: Responsive.w(18),
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOM ICONS (EXACT MATCH TO IMAGE)
// ============================================================================

/// Red Shopping Bag + Yellow "%" Price Tag Icon (Customer)
class _CustomerBagIconPainter extends CustomPainter {
  const _CustomerBagIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 46, size.height / 46);
    final outline = Paint()
      ..color = const Color(0xFF0A2240)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Handle
    final handle = Path()
      ..moveTo(14, 15)
      ..cubicTo(14, 4, 28, 4, 28, 15);
    canvas.drawPath(handle, outline);

    // Red Bag Body
    final bag = Path()
      ..moveTo(8, 15)
      ..lineTo(34, 15)
      ..lineTo(37, 40)
      ..lineTo(5, 40)
      ..close();
    canvas.drawPath(bag, Paint()..color = const Color(0xFFE53935));
    canvas.drawPath(bag, outline);

    // Yellow "%" Tag on bottom-right
    canvas.save();
    canvas.translate(33, 28);
    canvas.rotate(-0.18);
    final tag = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-7, -5, 16, 20),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(tag, Paint()..color = const Color(0xFFFFC107));
    canvas.drawRRect(tag, outline..strokeWidth = 1.8);

    final tp = TextPainter(
      text: const TextSpan(
        text: '%',
        style: TextStyle(
          color: Color(0xFF0A2240),
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(-4, 0));
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Red & White Striped Awning Storefront Icon (Merchant)
class _MerchantShopIconPainter extends CustomPainter {
  const _MerchantShopIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 46, size.height / 46);
    final outline = Paint()
      ..color = const Color(0xFF0A2240)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Store Body
    const bodyRect = Rect.fromLTWH(8, 22, 30, 19);
    canvas.drawRect(bodyRect, Paint()..color = Colors.white);
    canvas.drawRect(bodyRect, outline);

    // Red Door (Left)
    const doorRect = Rect.fromLTWH(12, 27, 9, 14);
    canvas.drawRect(doorRect, Paint()..color = const Color(0xFFE53935));
    canvas.drawRect(doorRect, outline);
    canvas.drawCircle(const Offset(18.5, 34), 1.1, Paint()..color = Colors.white);

    // Window (Right)
    const winRect = Rect.fromLTWH(24, 27, 10, 8);
    canvas.drawRect(winRect, Paint()..color = const Color(0xFFF3F7FA));
    canvas.drawRect(winRect, outline);

    // Awning Base (Top Roof)
    final awning = Path()
      ..moveTo(9, 11)
      ..lineTo(37, 11)
      ..lineTo(41, 21)
      ..lineTo(5, 21)
      ..close();
    canvas.drawPath(awning, Paint()..color = Colors.white);

    // Red Stripes on Awning
    final redPaint = Paint()..color = const Color(0xFFE30613);
    canvas.drawPath(
      Path()
        ..moveTo(9, 11)
        ..lineTo(15, 11)
        ..lineTo(13, 21)
        ..lineTo(5, 21)
        ..close(),
      redPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(20, 11)
        ..lineTo(26, 11)
        ..lineTo(27, 21)
        ..lineTo(19, 21)
        ..close(),
      redPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(31, 11)
        ..lineTo(37, 11)
        ..lineTo(41, 21)
        ..lineTo(33, 21)
        ..close(),
      redPaint,
    );

    canvas.drawPath(awning, outline);

    // Ground Base Line
    canvas.drawLine(const Offset(5, 41), const Offset(41, 41), outline);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
