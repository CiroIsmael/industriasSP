import 'package:flutter/material.dart';
import '../styles/app_styles.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? elevation;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool hasShadow;
  final Border? border;

  const CustomCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.elevation,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
    this.hasShadow = true,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final cardColor = backgroundColor ?? colorScheme.surface;
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(12);
    final effectiveElevation = elevation ?? (hasShadow ? 4.0 : 0.0);

    return Container(
      margin: margin ?? AppStyles.defaultCardMargin,
      child: Material(
        type: MaterialType.card,
        color: cardColor,
        elevation: effectiveElevation,
        borderRadius: effectiveBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: effectiveBorderRadius,
          child: Container(
            padding: padding ?? AppStyles.cardPadding,
            decoration: BoxDecoration(
              borderRadius: effectiveBorderRadius,
              border: border,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}