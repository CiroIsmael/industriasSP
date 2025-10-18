import 'package:flutter/material.dart';
import '../styles/app_styles.dart';

enum ButtonType { primary, secondary, outline, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    this.width,
    this.height = 48.0,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Configuración base del botón
    ButtonStyle baseStyle = ButtonStyle(
      minimumSize: WidgetStateProperty.all(Size(64, height)),
      padding: WidgetStateProperty.all(padding ?? AppStyles.buttonPadding),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(10),
        ),
      ),
    );

    // Estilo específico según el tipo
    ButtonStyle buttonStyle;
    switch (type) {
      case ButtonType.primary:
        buttonStyle = baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.12);
            }
            return backgroundColor ?? colorScheme.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }
            return foregroundColor ?? colorScheme.onPrimary;
          }),
        );
        break;
      case ButtonType.secondary:
        buttonStyle = baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.12);
            }
            return backgroundColor ?? colorScheme.secondary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }
            return foregroundColor ?? colorScheme.onSecondary;
          }),
        );
        break;
      case ButtonType.outline:
        buttonStyle = baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.transparent;
            }
            return backgroundColor ?? Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }
            return foregroundColor ?? colorScheme.primary;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(color: colorScheme.onSurface.withValues(alpha: 0.12));
            }
            return BorderSide(color: colorScheme.primary);
          }),
        );
        break;
      case ButtonType.text:
        buttonStyle = baseStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }
            return foregroundColor ?? colorScheme.primary;
          }),
        );
        break;
    }

    // Contenido del botón
    Widget buttonContent = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getLoaderColor(context, type, isDisabled),
              ),
            ),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Text(text),
                ],
              )
            : Text(text);

    // Widget del botón según el tipo
    Widget button;
    switch (type) {
      case ButtonType.primary:
      case ButtonType.secondary:
        button = ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: buttonStyle,
          child: buttonContent,
        );
        break;
      case ButtonType.outline:
        button = OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: buttonStyle,
          child: buttonContent,
        );
        break;
      case ButtonType.text:
        button = TextButton(
          onPressed: isDisabled ? null : onPressed,
          style: buttonStyle,
          child: buttonContent,
        );
        break;
    }

    // Contenedor final
    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    } else if (width != null) {
      return SizedBox(
        width: width,
        child: button,
      );
    } else {
      return button;
    }
  }

  Color _getLoaderColor(BuildContext context, ButtonType type, bool isDisabled) {
    if (isDisabled) {
      return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38);
    }
    
    switch (type) {
      case ButtonType.outline:
      case ButtonType.text:
        return Theme.of(context).colorScheme.primary;
      case ButtonType.primary:
        return Theme.of(context).colorScheme.onPrimary;
      case ButtonType.secondary:
        return Theme.of(context).colorScheme.onSecondary;
    }
  }
}