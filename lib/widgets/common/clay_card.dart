// lib/widgets/common/clay_card.dart
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class ClayCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double borderRadius;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final double elevation;
  final Color? shadowColor;
  final Border? border;

  const ClayCard({
    super.key,
    required this.child,
    this.color,
    this.borderRadius = 16,
    this.padding,
    this.onTap,
    this.elevation = 3,
    this.shadowColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? (isDark ? const Color(0xFF111827) : AppColors.surface);
    final defaultBorder = Border.all(
      color: isDark ? const Color(0xFF1F2937) : AppColors.border,
      width: 1,
    );
    final shadow = shadowColor ??
        (isDark ? Colors.black.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.04));

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ?? defaultBorder,
        boxShadow: [
          BoxShadow(
            color: shadow,
            blurRadius: elevation * 4,
            offset: Offset(0, elevation),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          hoverColor: AppColors.primary.withValues(alpha: 0.03),
          splashColor: AppColors.primary.withValues(alpha: 0.06),
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double borderRadius;
  final Color? tint;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 16,
    this.tint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: (tint ?? Colors.white).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      ),
    );
  }
}
