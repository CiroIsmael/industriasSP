import 'package:flutter/material.dart';
import '../../models/kpi_model.dart';

/// Widget de tarjeta para mostrar una métrica KPI
class KpiCard extends StatelessWidget {
  final KpiMetric metric;
  final VoidCallback? onTap;
  final bool showTrend;
  final bool isCompact;
  final bool isIndustrial;

  const KpiCard({
    super.key,
    required this.metric,
    this.onTap,
    this.showTrend = true,
    this.isCompact = false,
    this.isIndustrial = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isCompact ? 12.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header con título e icono
              Row(
                children: [
                  Expanded(
                    child: Text(
                      metric.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: isCompact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildKpiIcon(),
                ],
              ),
              
              SizedBox(height: isCompact ? 8 : 12),
              
              // Valor principal
              Text(
                metric.formattedValue,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: isCompact ? 24 : 32,
                ),
              ),
              
              if (showTrend && metric.formattedChange != null) ...[
                const SizedBox(height: 4),
                _buildTrendIndicator(theme),
              ],
              
              if (!isCompact && metric.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  metric.description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiIcon() {
    IconData iconData;
    Color iconColor;
    
    if (isIndustrial) {
      // Iconos específicos para métricas industriales
      switch (metric.id) {
        case 'oee':
          iconData = Icons.precision_manufacturing;
          iconColor = Colors.indigo;
          break;
        case 'downtime':
          iconData = Icons.warning_amber;
          iconColor = Colors.orange;
          break;
        case 'quality_rate':
          iconData = Icons.verified;
          iconColor = Colors.green;
          break;
        case 'defect_rate':
          iconData = Icons.error_outline;
          iconColor = Colors.red;
          break;
        case 'resource_utilization':
          iconData = Icons.people;
          iconColor = Colors.blue;
          break;
        case 'energy_consumption':
          iconData = Icons.bolt;
          iconColor = Colors.amber;
          break;
        default:
          iconData = Icons.factory;
          iconColor = Colors.blueGrey;
      }
    } else {
      // Iconos para métricas principales
      switch (metric.id) {
        case 'products_total':
          iconData = Icons.inventory_2_outlined;
          iconColor = Colors.blue;
          break;
        case 'stock_total':
          iconData = Icons.warehouse_outlined;
          iconColor = Colors.green;
          break;
        case 'inventory_value':
          iconData = Icons.attach_money_outlined;
          iconColor = Colors.amber;
          break;
        case 'orders_total':
        case 'orders_completed':
        case 'orders_pending':
          iconData = Icons.receipt_long_outlined;
          iconColor = Colors.purple;
          break;
        case 'productivity_overall':
          iconData = Icons.trending_up_outlined;
          iconColor = Colors.orange;
          break;
        case 'efficiency_overall':
          iconData = Icons.speed_outlined;
          iconColor = Colors.teal;
          break;
        default:
          iconData = Icons.analytics_outlined;
          iconColor = Colors.grey;
      }
    }
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: isIndustrial ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: isIndustrial ? Border.all(
          color: iconColor.withValues(alpha: 0.3),
          width: 1,
        ) : null,
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: isCompact ? 20 : 24,
      ),
    );
  }

  Widget _buildTrendIndicator(ThemeData theme) {
    final change = metric.changePercentage;
    if (change == null) return const SizedBox.shrink();
    
    final isPositive = change >= 0;
    final color = metric.isPositiveTrend
        ? (isPositive ? Colors.green : Colors.red)
        : (isPositive ? Colors.red : Colors.green);
    
    return Row(
      children: [
        Icon(
          isPositive ? Icons.arrow_upward : Icons.arrow_downward,
          color: color,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          metric.formattedChange!,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'vs anterior',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Widget de tarjeta compacta para métricas
class CompactKpiCard extends StatelessWidget {
  final KpiMetric metric;
  final VoidCallback? onTap;

  const CompactKpiCard({
    super.key,
    required this.metric,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KpiCard(
      metric: metric,
      onTap: onTap,
      isCompact: true,
      showTrend: true,
    );
  }
}
