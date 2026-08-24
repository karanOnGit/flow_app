import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum ButtonVariant { primary, secondary, outlined, danger, dark }

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final ButtonVariant variant;
  final double height;
  final double? width;
  final double borderRadius;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = ButtonVariant.primary,
    this.height = 56,
    this.width,
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    BoxDecoration decoration;
    Color textColor;

    switch (variant) {
      case ButtonVariant.primary:
        decoration = BoxDecoration(
          gradient: isDisabled
              ? LinearGradient(
                  colors: [
                    AppColors.primary.withAlpha(120),
                    AppColors.primaryDark.withAlpha(120),
                  ],
                )
              : AppColors.brandGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(80),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        );
        textColor = Colors.white;
        break;

      case ButtonVariant.secondary:
        decoration = BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(borderRadius),
        );
        textColor = AppColors.primary;
        break;

      case ButtonVariant.outlined:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.border,
            width: 1.5,
          ),
        );
        textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
        break;

      case ButtonVariant.danger:
        decoration = BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.error.withAlpha(80),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        );
        textColor = Colors.white;
        break;

      case ButtonVariant.dark:
        decoration = BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(90),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
        );
        textColor = Colors.white;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width ?? double.infinity,
      height: height,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: Colors.white12,
          highlightColor: Colors.white10,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(textColor),
                    ),
                  ),
                  const SizedBox(width: 12),
                ] else if (leadingIcon != null) ...[
                  leadingIcon!,
                  const SizedBox(width: 10),
                ],
                Text(
                  text,
                  style: AppTypography.buttonText(color: textColor),
                ),
                if (!isLoading && trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  trailingIcon!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
