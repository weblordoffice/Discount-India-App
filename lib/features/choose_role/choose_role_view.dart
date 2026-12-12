import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_responsive.dart';
import 'choose_role_controller.dart';

/// Per-role color set used by the cards and the Continue button.
class _RolePalette {
  const _RolePalette({
    required this.main,
    required this.softBg,
    required this.selectedBg,
    required this.chipText,
  });

  final Color main;
  final Color softBg;
  final Color selectedBg;
  final Color chipText;
}

const _customerPalette = _RolePalette(
  main: Color(0xFF0A47FF),
  softBg: Color(0xFFEAF0FF),
  selectedBg: Color(0xFFF3F6FF),
  chipText: Color(0xFF0A3BCC),
);

const _merchantPalette = _RolePalette(
  main: Color(0xFF0E9F6E),
  softBg: Color(0xFFE6F7EF),
  selectedBg: Color(0xFFF1FBF6),
  chipText: Color(0xFF0A7A54),
);

class ChooseRoleView extends GetView<ChooseRoleController> {
  const ChooseRoleView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: Stack(
          children: [
            // Soft ambient top-right accent blob
            Positioned(
              top: -r.h(80),
              right: -r.w(70),
              child: _AmbientBlob(
                size: r.w(240),
                color: AppColors.primaryLight.withValues(alpha: 0.10),
              ),
            ),

            // Soft ambient bottom-left accent blob
            Positioned(
              bottom: -r.h(90),
              left: -r.w(80),
              child: _AmbientBlob(
                size: r.w(260),
                color: AppColors.merchantBorder.withValues(alpha: 0.14),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.horizontalPadding,
                    vertical: r.h(24),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: r.maxContentWidth),
                    child: _AnimatedRoleBody(
                      controller: controller,
                      responsive: r,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientBlob extends StatelessWidget {
  const _AmbientBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}

class _AnimatedRoleBody extends StatefulWidget {
  const _AnimatedRoleBody({
    required this.controller,
    required this.responsive,
  });

  final ChooseRoleController controller;
  final AppResponsive responsive;

  @override
  State<_AnimatedRoleBody> createState() => _AnimatedRoleBodyState();
}

class _AnimatedRoleBodyState extends State<_AnimatedRoleBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Animation<double> _fade(double start, double end) => CurvedAnimation(
    parent: _animController,
    curve: Interval(start, end, curve: Curves.easeOutCubic),
  );

  Animation<Offset> _slide(double start, double end) => Tween<Offset>(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  ).animate(_fade(start, end));

  Widget _staggered(double start, double end, Widget child) {
    return FadeTransition(
      opacity: _fade(start, end),
      child: SlideTransition(position: _slide(start, end), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.responsive;
    final c = widget.controller;

    // One fixed height for both cards so they always match.
    final cardHeight = r.h(118);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        _staggered(
          0.0,
          0.5,
          Column(
            children: [
              Container(
                width: r.w(56),
                height: r.w(56),
                decoration: BoxDecoration(
                  color: _customerPalette.main,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: _customerPalette.main.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.groups_rounded,
                  color: Colors.white,
                  size: r.w(30),
                ),
              ),
              SizedBox(height: r.h(18)),
              Text(
                'Choose Your Role',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: r.sp(26),
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              SizedBox(height: r.h(6)),
              Text(
                'Select how you want to continue',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: r.sp(14.5),
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.h(30)),

        // Customer card
        _staggered(
          0.15,
          0.7,
          Obx(
                () => _RoleOptionCard(
              responsive: r,
              height: cardHeight,
              title: 'Customer',
              subtitle: 'Shop, compare & earn cashback',
              chips: const ['Cashback', 'Deals'],
              icon: Icons.shopping_cart_rounded,
              palette: _customerPalette,
              selected: c.isSelected(UserRole.customer),
              onTap: () => c.selectRole(UserRole.customer),
            ),
          ),
        ),
        SizedBox(height: r.h(14)),

        // Merchant card
        _staggered(
          0.28,
          0.82,
          Obx(
                () => _RoleOptionCard(
              responsive: r,
              height: cardHeight,
              title: 'Merchant',
              subtitle: 'Manage your store & grow',
              chips: const ['Inventory', 'Analytics'],
              icon: Icons.storefront_rounded,
              palette: _merchantPalette,
              selected: c.isSelected(UserRole.merchant),
              onTap: () => c.selectRole(UserRole.merchant),
            ),
          ),
        ),
        SizedBox(height: r.h(28)),

        // Continue button
        _staggered(
          0.45,
          1.0,
          Obx(() {
            final role = c.selectedRole.value;
            return _ContinueButton(
              responsive: r,
              label: role == null
                  ? 'Select a Role'
                  : role == UserRole.customer
                  ? 'Continue as Customer'
                  : 'Continue as Merchant',
              color: role == null
                  ? const Color(0xFFCBD5E1)
                  : role == UserRole.customer
                  ? _customerPalette.main
                  : _merchantPalette.main,
              enabled: role != null,
              onPressed: c.continueWithRole,
            );
          }),
        ),
      ],
    );
  }
}

class _RoleOptionCard extends StatefulWidget {
  const _RoleOptionCard({
    required this.responsive,
    required this.height,
    required this.title,
    required this.subtitle,
    required this.chips,
    required this.icon,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppResponsive responsive;
  final double height;
  final String title;
  final String subtitle;
  final List<String> chips;
  final IconData icon;
  final _RolePalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_RoleOptionCard> createState() => _RoleOptionCardState();
}

class _RoleOptionCardState extends State<_RoleOptionCard> {
  bool _pressed = false;

  static const _duration = Duration(milliseconds: 220);

  void _handleTap() {
    HapticFeedback.selectionClick();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.responsive;
    final p = widget.palette;
    final sel = widget.selected;
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      selected: sel,
      label: '${widget.title}. ${widget.subtitle}',
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: _duration,
          curve: Curves.easeOutCubic,
          height: widget.height,
          decoration: BoxDecoration(
            color: sel ? p.selectedBg : Colors.white,
            borderRadius: radius,
            border: Border.all(
              color: sel ? p.main : const Color(0xFFE3E8F0),
              width: sel ? 1.8 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: p.main.withValues(alpha: sel ? 0.18 : 0.06),
                blurRadius: sel ? 24 : 14,
                offset: Offset(0, sel ? 10 : 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              splashColor: p.main.withValues(alpha: 0.08),
              highlightColor: p.main.withValues(alpha: 0.04),
              onTap: _handleTap,
              onHighlightChanged: (v) {
                if (mounted) setState(() => _pressed = v);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.w(16)),
                child: Row(
                  children: [
                    // Icon badge
                    AnimatedContainer(
                      duration: _duration,
                      curve: Curves.easeOutCubic,
                      width: r.w(56),
                      height: r.w(56),
                      decoration: BoxDecoration(
                        color: sel ? p.main : p.softBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        widget.icon,
                        color: sel ? Colors.white : p.main,
                        size: r.w(28),
                      ),
                    ),
                    SizedBox(width: r.w(14)),

                    // Texts + chips
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: r.sp(17),
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: r.h(3)),
                          Text(
                            widget.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: r.sp(12.5),
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: r.h(8)),
                          Wrap(
                            spacing: r.w(6),
                            children: widget.chips
                                .map((t) => _Chip(
                              text: t,
                              bg: p.softBg,
                              fg: p.chipText,
                              responsive: r,
                            ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: r.w(8)),

                    // Radio / tick
                    _SelectIndicator(
                      selected: sel,
                      color: p.main,
                      size: r.w(24),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.text,
    required this.bg,
    required this.fg,
    required this.responsive,
  });

  final String text;
  final Color bg;
  final Color fg;
  final AppResponsive responsive;

  @override
  Widget build(BuildContext context) {
    final r = responsive;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.w(8), vertical: r.h(3)),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: r.sp(11),
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _SelectIndicator extends StatelessWidget {
  const _SelectIndicator({
    required this.selected,
    required this.color,
    required this.size,
  });

  final bool selected;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? color : Colors.transparent,
        border: Border.all(
          color: selected ? color : const Color(0xFFCBD5E1),
          width: 2,
        ),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: size * 0.65,
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.responsive,
    required this.label,
    required this.color,
    required this.enabled,
    required this.onPressed,
  });

  final AppResponsive responsive;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final r = responsive;
    final radius = BorderRadius.circular(16);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      height: 56,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        boxShadow: enabled
            ? [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ]
            : const [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          // Still tappable when nothing is selected, so the controller
          // can show the "Select a role" hint.
          onTap: onPressed,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.w(16)),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Row(
                  key: ValueKey(label),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: r.sp(16),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    SizedBox(width: r.w(8)),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: r.w(20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}