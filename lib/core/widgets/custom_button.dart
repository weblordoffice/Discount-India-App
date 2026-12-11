import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/app_responsive.dart';

enum CustomButtonVariant { primary, outlined, soft }

/// Reusable, animated button supporting primary gradient, outlined, and soft styles.
class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.trailingIcon,
    this.height = 54,
    this.borderRadius = 16,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.gradient,
    this.width = double.infinity,
  });

  final String label;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final double height;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final double? width;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  bool get _interactive =>
      !widget.isDisabled && !widget.isLoading && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final radius = BorderRadius.circular(widget.borderRadius);
    final isPrimary = widget.variant == CustomButtonVariant.primary;
    final isOutlined = widget.variant == CustomButtonVariant.outlined;
    final effectiveHeight = r.h(widget.height);

    final effectiveFg =
        widget.foregroundColor ??
        (isPrimary ? Colors.white : AppColors.textPrimary);

    final effectiveGradient = isPrimary
        ? (widget.gradient ??
              const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ))
        : null;

    final effectiveBg = isPrimary
        ? null
        : (widget.backgroundColor ??
              (isOutlined ? AppColors.surface : AppColors.surfaceSubtle));

    return AnimatedScale(
      scale: _pressed && _interactive ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: widget.isDisabled ? 0.55 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: Container(
          width: widget.width,
          height: effectiveHeight,
          decoration: BoxDecoration(
            color: effectiveBg,
            gradient: effectiveGradient,
            borderRadius: radius,
            border: isOutlined
                ? Border.all(
                    color: widget.borderColor ?? AppColors.border,
                    width: 1.4,
                  )
                : null,
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: _interactive ? widget.onPressed : null,
              onHighlightChanged: (value) {
                if (mounted) setState(() => _pressed = value);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: widget.isLoading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              effectiveFg,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.leadingIcon != null) ...[
                              widget.leadingIcon!,
                              const SizedBox(width: 10),
                            ],
                            Flexible(
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: r.sp(15.5),
                                  fontWeight: FontWeight.w700,
                                  color: effectiveFg,
                                  letterSpacing: -0.1,
                                ),
                              ),
                            ),
                            if (widget.trailingIcon != null) ...[
                              const SizedBox(width: 10),
                              widget.trailingIcon!,
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
