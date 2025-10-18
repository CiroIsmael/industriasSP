import 'package:flutter/material.dart';
import '../models/report_model.dart';

class ReportCard extends StatelessWidget {
  final Report report;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onExport;
  final bool showActions;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.onDelete,
    this.onExport,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Report Type Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTypeColor(report.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTypeIcon(report.type),
                      color: _getTypeColor(report.type),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Title and Type
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getTypeDisplayName(report.type),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getTypeColor(report.type),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Actions
                  if (showActions)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              Icon(Icons.visibility),
                              SizedBox(width: 8),
                              Text('Ver Detalles'),
                            ],
                          ),
                        ),
                        if (onExport != null)
                          const PopupMenuItem(
                            value: 'export',
                            child: Row(
                              children: [
                                Icon(Icons.download),
                                SizedBox(width: 8),
                                Text('Exportar'),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Eliminar', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                      ],
                      onSelected: (value) {
                        switch (value) {
                          case 'view':
                            onTap?.call();
                            break;
                          case 'export':
                            onExport?.call();
                            break;
                          case 'delete':
                            onDelete?.call();
                            break;
                        }
                      },
                    ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Description
              if (report.description.isNotEmpty) ...[
                Text(
                  report.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],
              
              // Report Info
              Row(
                children: [
                  // Period
                  _buildInfoChip(
                    Icons.calendar_today,
                    _getPeriodDisplayName(report.period),
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  
                  // Date Range
                  _buildInfoChip(
                    Icons.date_range,
                    '${_formatDate(report.startDate)} - ${_formatDate(report.endDate)}',
                    Colors.green,
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Key Metrics (if available)
              if (report.summary.metrics.isNotEmpty) ...[
                Text(
                  'Métricas Clave',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _buildKeyMetrics(report.summary.metrics),
                ),
                const SizedBox(height: 12),
              ],
              
              // Footer
              Row(
                children: [
                  // Generated info
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Generado ${_formatDateTime(report.generatedAt)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Charts and Tables count
                  if (report.charts.isNotEmpty || report.tables.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (report.charts.isNotEmpty) ...[
                            Icon(
                              Icons.bar_chart,
                              size: 14,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${report.charts.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          if (report.charts.isNotEmpty && report.tables.isNotEmpty)
                            const SizedBox(width: 8),
                          if (report.tables.isNotEmpty) ...[
                            Icon(
                              Icons.table_chart,
                              size: 14,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${report.tables.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildKeyMetrics(Map<String, dynamic> metrics) {
    return metrics.entries.take(3).map((entry) {
      final value = entry.value;
      String displayValue;
      
      if (value is double) {
        displayValue = value.toStringAsFixed(1);
      } else if (value is int) {
        displayValue = value.toString();
      } else {
        displayValue = value.toString();
      }
      
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${_formatMetricKey(entry.key)}: $displayValue',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }).toList();
  }

  String _formatMetricKey(String key) {
    switch (key) {
      case 'totalProjects':
        return 'Proyectos';
      case 'completedProjects':
        return 'Completados';
      case 'activeProjects':
        return 'Activos';
      case 'overdueProjects':
        return 'Vencidos';
      case 'averageProgress':
        return 'Progreso Prom';
      case 'totalResources':
        return 'Recursos';
      case 'availableResources':
        return 'Disponibles';
      case 'assignedResources':
        return 'Asignados';
      case 'averageUtilization':
        return 'Utilización';
      case 'totalTasks':
        return 'Tareas';
      case 'completedTasks':
        return 'Completadas';
      case 'completionRate':
        return 'Tasa Compl';
      case 'totalBudget':
        return 'Presupuesto';
      case 'totalActualCost':
        return 'Costo Real';
      case 'budgetVariance':
        return 'Variación';
      case 'performanceScore':
        return 'Rendimiento';
      default:
        return key;
    }
  }

  IconData _getTypeIcon(ReportType type) {
    switch (type) {
      case ReportType.projectSummary:
        return Icons.folder;
      case ReportType.resourceUtilization:
        return Icons.people;
      case ReportType.taskProgress:
        return Icons.task;
      case ReportType.costAnalysis:
        return Icons.attach_money;
      case ReportType.timeTracking:
        return Icons.schedule;
      case ReportType.performance:
        return Icons.trending_up;
    }
  }

  Color _getTypeColor(ReportType type) {
    switch (type) {
      case ReportType.projectSummary:
        return Colors.blue;
      case ReportType.resourceUtilization:
        return Colors.green;
      case ReportType.taskProgress:
        return Colors.orange;
      case ReportType.costAnalysis:
        return Colors.red;
      case ReportType.timeTracking:
        return Colors.purple;
      case ReportType.performance:
        return Colors.teal;
    }
  }

  String _getTypeDisplayName(ReportType type) {
    switch (type) {
      case ReportType.projectSummary:
        return 'Resumen de Proyectos';
      case ReportType.resourceUtilization:
        return 'Utilización de Recursos';
      case ReportType.taskProgress:
        return 'Progreso de Tareas';
      case ReportType.costAnalysis:
        return 'Análisis de Costos';
      case ReportType.timeTracking:
        return 'Seguimiento de Tiempo';
      case ReportType.performance:
        return 'Rendimiento';
    }
  }

  String _getPeriodDisplayName(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.daily:
        return 'Diario';
      case ReportPeriod.weekly:
        return 'Semanal';
      case ReportPeriod.monthly:
        return 'Mensual';
      case ReportPeriod.quarterly:
        return 'Trimestral';
      case ReportPeriod.yearly:
        return 'Anual';
      case ReportPeriod.custom:
        return 'Personalizado';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 0) {
      return 'hace ${difference.inDays} día${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'hace ${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'hace ${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'hace un momento';
    }
  }
}