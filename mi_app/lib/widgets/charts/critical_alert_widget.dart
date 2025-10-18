import 'package:flutter/material.dart';
import '../../models/kpi_model.dart';

/// Widget para mostrar alertas visuales de métricas críticas
class CriticalAlertWidget extends StatelessWidget {
  final List<KpiMetric> criticalMetrics;
  final VoidCallback? onViewDetails;

  const CriticalAlertWidget({
    super.key,
    required this.criticalMetrics,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (criticalMetrics.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        color: colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado de alerta
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: colorScheme.onErrorContainer,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alertas Críticas',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${criticalMetrics.length} métrica${criticalMetrics.length > 1 ? 's' : ''} requiere${criticalMetrics.length > 1 ? 'n' : ''} atención',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onViewDetails != null)
                    IconButton(
                      onPressed: onViewDetails,
                      icon: Icon(
                        Icons.info_outline,
                        color: colorScheme.onErrorContainer,
                      ),
                      tooltip: 'Ver detalles',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Lista de métricas críticas
              ...criticalMetrics.take(3).map((metric) => _buildCriticalMetricItem(
                context,
                metric,
                theme,
                colorScheme,
              )),
              
              // Mostrar indicador si hay más métricas
              if (criticalMetrics.length > 3)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Y ${criticalMetrics.length - 3} más...',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer.withValues(alpha: 0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCriticalMetricItem(
    BuildContext context,
    KpiMetric metric,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: _getSeverityColor(metric, colorScheme),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _getCriticalMessage(metric),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.onErrorContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              metric.formattedValue,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(KpiMetric metric, ColorScheme colorScheme) {
    // Determinar la severidad basada en el tipo de métrica y su valor
    switch (metric.id) {
      case 'stock_total':
        if (metric.value < 10) return Colors.red;
        if (metric.value < 20) return Colors.orange;
        return Colors.yellow;
      case 'productivity_overall':
      case 'efficiency_overall':
        if (metric.value < 70) return Colors.red;
        if (metric.value < 80) return Colors.orange;
        return Colors.yellow;
      case 'orders_pending':
        if (metric.value > 15) return Colors.red;
        if (metric.value > 10) return Colors.orange;
        return Colors.yellow;
      default:
        return Colors.orange;
    }
  }

  String _getCriticalMessage(KpiMetric metric) {
    switch (metric.id) {
      case 'stock_total':
        return 'Stock crítico - Reabastecimiento urgente';
      case 'productivity_overall':
        return 'Productividad por debajo del objetivo';
      case 'efficiency_overall':
        return 'Eficiencia operacional baja';
      case 'orders_pending':
        return 'Acumulación de pedidos pendientes';
      default:
        return 'Requiere atención inmediata';
    }
  }
}

/// Widget de alerta flotante para notificaciones críticas
class FloatingCriticalAlert extends StatefulWidget {
  final KpiMetric metric;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;

  const FloatingCriticalAlert({
    super.key,
    required this.metric,
    this.onDismiss,
    this.onAction,
  });

  @override
  State<FloatingCriticalAlert> createState() => _FloatingCriticalAlertState();
}

class _FloatingCriticalAlertState extends State<FloatingCriticalAlert>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.priority_high,
                    color: colorScheme.onErrorContainer,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.metric.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Valor crítico: ${widget.metric.formattedValue}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onAction != null)
                    TextButton(
                      onPressed: widget.onAction,
                      child: Text(
                        'Acción',
                        style: TextStyle(
                          color: colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: widget.onDismiss,
                    icon: Icon(
                      Icons.close,
                      color: colorScheme.onErrorContainer,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}