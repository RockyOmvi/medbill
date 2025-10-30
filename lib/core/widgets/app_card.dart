import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Gradient? gradient;
  final bool hasShadow;
  final bool isElevated;
  final bool hasGlow;
  final Color? glowColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.gradient,
    this.hasShadow = true,
    this.isElevated = false,
    this.hasGlow = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    // Choose decoration based on elevation level
    BoxDecoration baseDecoration = isElevated 
        ? AppTheme.elevatedCardDecoration 
        : AppTheme.cardDecoration;
    
    // Apply custom gradient or color
    final decoration = baseDecoration.copyWith(
      gradient: gradient ?? baseDecoration.gradient,
      color: gradient == null ? (backgroundColor ?? baseDecoration.color) : null,
      boxShadow: hasShadow ? [
        ...?baseDecoration.boxShadow,
        if (hasGlow && glowColor != null)
          BoxShadow(
            color: glowColor!.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
      ] : null,
    );

    final content = Padding(
      padding: padding ?? const EdgeInsets.all(20.0),
      child: child,
    );

    return AnimatedContainer(
      duration: AppTheme.quickDuration,
      decoration: decoration,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(
                  isElevated ? 20 : 16
                ),
                child: content,
              ),
            )
          : content,
    );
  }
}
