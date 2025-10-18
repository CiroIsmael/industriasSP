import 'package:flutter/material.dart';

enum StatusType { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String text;
  final StatusType type;
  final double? fontSize;
  final bool outlined;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  const StatusBadge({
    super.key,
    required this.text,
    this.type = StatusType.neutral,
    this.fontSize,
    this.outlined = false,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, textColor) = _getColors(context, type);

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : backgroundColor,
        border: outlined ? Border.all(color: backgroundColor, width: 1) : null,
        borderRadius: borderRadius ?? BorderRadius.circular(6),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: outlined ? backgroundColor : textColor,
          fontSize: fontSize ?? 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  (Color, Color) _getColors(BuildContext context, StatusType type) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    switch (type) {
      case StatusType.success:
        return (Colors.green.shade100, Colors.green.shade800);
      case StatusType.warning:
        return (Colors.orange.shade100, Colors.orange.shade800);
      case StatusType.error:
        return (Colors.red.shade100, Colors.red.shade800);
      case StatusType.info:
        return (Colors.blue.shade100, Colors.blue.shade800);
      case StatusType.neutral:
        return (colorScheme.surfaceContainerHighest, colorScheme.onSurfaceVariant);
    }
  }
}