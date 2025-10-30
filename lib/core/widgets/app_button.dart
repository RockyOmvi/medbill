import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;
  final Gradient? gradient;
  final double? width;
  final double? height;
  final bool isPill;
  final bool hasGlow;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.gradient,
    this.width,
    this.height,
    this.isPill = true,
    this.hasGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = isPill ? 25.0 : 12.0;
    final isEnabled = onPressed != null && !isLoading;
    
    // Use gradient or fallback to solid color
    final effectiveGradient = gradient ?? 
        (isOutlined ? null : AppTheme.primaryGradient);
    
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, color: isOutlined ? AppTheme.primaryBlue : Colors.white),
            const SizedBox(width: AppTheme.spacing8),
          ],
          Text(
            label,
            style: TextStyle(
              color: isOutlined ? AppTheme.primaryBlue : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ],
    );

    return AnimatedContainer(
      duration: AppTheme.quickDuration,
      width: width,
      height: height ?? 50,
      decoration: BoxDecoration(
        gradient: isOutlined ? null : effectiveGradient,
        color: isOutlined ? Colors.transparent : backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: isOutlined 
            ? Border.all(color: AppTheme.primaryBlue, width: 2)
            : null,
        boxShadow: hasGlow && !isOutlined && isEnabled ? [
          BoxShadow(
            color: (effectiveGradient?.colors.first ?? AppTheme.primaryBlue)
                .withValues(alpha: 0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ] : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing24, 
              vertical: AppTheme.spacing12
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
