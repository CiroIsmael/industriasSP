import 'package:flutter/material.dart';

class ChartBar extends StatelessWidget {
  final String label;
  final double value;
  final double maxValue;
  final Color? barColor;
  final bool showValue;

  const ChartBar({
    super.key,
    required this.label,
    required this.value,
    required this.maxValue,
    this.barColor,
    this.showValue = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveBarColor = barColor ?? colorScheme.primary;
    final heightFactor = maxValue > 0 ? value / maxValue : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showValue)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: effectiveBarColor.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value.toStringAsFixed(0),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        const SizedBox(height: 4),
        SizedBox(
          height: 120,
          width: 36,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Contenedor base
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              // Barra de valor
              FractionallySizedBox(
                heightFactor: heightFactor.toDouble(),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        effectiveBarColor,
                        effectiveBarColor.withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}