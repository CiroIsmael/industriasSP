import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/kpi_provider.dart';
import '../providers/notification_provider.dart';
import '../models/kpi_model.dart';
import '../models/alert_model.dart';
import '../widgets/charts/kpi_card.dart';
import '../widgets/charts/productivity_chart.dart';
import '../widgets/charts/bar_chart_widget.dart';
import '../widgets/charts/pie_chart_widget.dart';
import '../widgets/charts/critical_alert_widget.dart';
import 'package:go_router/go_router.dart';
import '../styles/app_styles.dart';

/// Pantalla principal del Dashboard de KPIs industriales
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  KpiPeriod _selectedPeriod = KpiPeriod.week;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeKpis();
    });
  }

  Future<void> _initializeKpis() async {
    final kpiProvider = Provider.of<KpiProvider>(context, listen: false);
    await kpiProvider.initialize();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });
    
    final kpiProvider = Provider.of<KpiProvider>(context, listen: false);
    await kpiProvider.refreshKpis();
    
    setState(() {
      _isRefreshing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Industrial', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppStyles.primaryColor, AppStyles.accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          // Notificaciones con badge
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              final unreadCount = notificationProvider.unreadCount;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => context.go('/notifications'),
                    tooltip: 'Notificaciones',
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppStyles.errorColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          
          // Selector de período
          PopupMenuButton<KpiPeriod>(
            icon: const Icon(Icons.date_range),
            onSelected: (KpiPeriod period) {
              setState(() {
                _selectedPeriod = period;
              });
              Provider.of<KpiProvider>(context, listen: false)
                  .changePeriod(period);
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: KpiPeriod.day,
                child: Row(
                  children: [
                    Icon(Icons.today),
                    SizedBox(width: 8),
                    Text('Hoy'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: KpiPeriod.week,
                child: Row(
                  children: [
                    Icon(Icons.view_week),
                    SizedBox(width: 8),
                    Text('Esta Semana'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: KpiPeriod.month,
                child: Row(
                  children: [
                    Icon(Icons.calendar_month),
                    SizedBox(width: 8),
                    Text('Este Mes'),
                  ],
                ),
              ),
            ],
          ),
          
          // Botón de actualizar
          IconButton(
            icon: _isRefreshing 
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.onPrimaryContainer,
                      ),
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _refreshData,
            tooltip: 'Actualizar datos',
          ),
          
          // Menú de opciones
          PopupMenuButton<String>(
            onSelected: (String value) {
              switch (value) {
                case 'timeline':
                  context.go('/timeline');
                  break;
                case 'export':
                  _exportData();
                  break;
                case 'settings':
                  _showSettings();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'timeline',
                child: Row(
                  children: [
                    Icon(Icons.timeline),
                    SizedBox(width: 8),
                    Text('Timeline de Proyectos'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Exportar Datos'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Configuración'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      
      body: Consumer<KpiProvider>(
        builder: (context, kpiProvider, child) {
          if (kpiProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando datos del dashboard...'),
                ],
              ),
            );
          }

          final dashboard = kpiProvider.dashboard;
          if (dashboard == null) {
            return _buildErrorState();
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado con período seleccionado
                  _buildPeriodHeader(theme),
                  const SizedBox(height: 16),
                  
                  // Navegación rápida
                  _buildQuickNavigationSection(theme),
                  const SizedBox(height: 16),
                  
                  // Alertas críticas
                  _buildCriticalAlertsSection(kpiProvider),
                  
                  // Tarjetas de KPIs principales
                  _buildKpiCards(dashboard.metrics),
                  const SizedBox(height: 24),
                  
                  // Gráfico de productividad
                  _buildProductivitySection(dashboard),
                  const SizedBox(height: 24),
                  
                  // Gráficos de inventario y órdenes
                  _buildInventoryOrdersSection(dashboard),
                  const SizedBox(height: 24),
                  
                  // Distribución de productos
                  _buildProductDistributionSection(dashboard),
                  const SizedBox(height: 24),
                  
                  // Alertas y notificaciones
                  _buildAlertsSection(dashboard, theme),
                ],
              ),
            ),
          );
        },
      ),
      
      // Botón flotante para acciones rápidas
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.go('/nuevo-pedido');
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Pedido'),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildPeriodHeader(ThemeData theme) {
    String periodText;
    switch (_selectedPeriod) {
      case KpiPeriod.day:
        periodText = 'Datos de Hoy';
        break;
      case KpiPeriod.week:
        periodText = 'Datos de Esta Semana';
        break;
      case KpiPeriod.month:
        periodText = 'Datos de Este Mes';
        break;
      case KpiPeriod.quarter:
        periodText = 'Datos de Este Trimestre';
        break;
      case KpiPeriod.year:
        periodText = 'Datos de Este Año';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppStyles.lightColor,
            AppStyles.surfaceColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppStyles.primaryColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppStyles.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.analytics,
              color: AppStyles.primaryColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard Industrial',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppStyles.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  periodText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppStyles.accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCards(List<KpiMetric> metrics) {
    // Separar métricas principales de las industriales
    final mainMetrics = metrics.where((m) => 
      ['stock_total', 'orders_total', 'orders_completed', 'inventory_value'].contains(m.id)
    ).toList();
    
    final industrialMetrics = metrics.where((m) => 
      ['oee', 'downtime', 'quality_rate', 'defect_rate', 'resource_utilization', 'energy_consumption'].contains(m.id)
    ).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Métricas principales
        if (mainMetrics.isNotEmpty) ...[
          Text(
            'Métricas Principales',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: mainMetrics.length,
            itemBuilder: (context, index) {
              final metric = mainMetrics[index];
              return KpiCard(
                metric: metric,
                onTap: () => _showMetricDetails(metric),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
        
        // Métricas industriales avanzadas
        if (industrialMetrics.isNotEmpty) ...[
          Text(
            'Métricas Industriales Avanzadas',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: industrialMetrics.length,
            itemBuilder: (context, index) {
              final metric = industrialMetrics[index];
              return KpiCard(
                metric: metric,
                onTap: () => _showMetricDetails(metric),
                isIndustrial: true,
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildProductivitySection(KpiDashboard dashboard) {
    final productivityData = dashboard.chartData
        .where((data) => data.label.contains('Productividad'))
        .toList();
    
    if (productivityData.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return ProductivityChart(
      data: productivityData,
      title: 'Tendencia de Productividad',
      height: 250,
    );
  }

  Widget _buildInventoryOrdersSection(KpiDashboard dashboard) {
    return Row(
      children: [
        // Gráfico de inventario
        Expanded(
          child: BarChartWidget(
            data: dashboard.chartData
                .where((data) => data.label.contains('Inventario'))
                .toList(),
            title: 'Valor de Inventario',
            height: 200,
            unit: 'S/',
          ),
        ),
        const SizedBox(width: 16),
        
        // Gráfico de órdenes
        Expanded(
          child: BarChartWidget(
            data: dashboard.chartData
                .where((data) => data.label.contains('Órdenes'))
                .toList(),
            title: 'Órdenes Procesadas',
            height: 200,
          ),
        ),
      ],
    );
  }

  Widget _buildProductDistributionSection(KpiDashboard dashboard) {
    final chartData = dashboard.chartData
        .where((data) => data.label.contains('Producto'))
        .toList();
    
    if (chartData.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // Convertir ChartData a CustomPieChartData
    final distributionData = chartData.map((data) => CustomPieChartData(
      label: data.label,
      value: data.value,
      color: data.color ?? Colors.blue,
      formattedValue: data.formattedValue,
    )).toList();
    
    return PieChartWidget(
      data: distributionData,
      title: 'Distribución de Productos',
      showLegend: true,
      showPercentages: true,
    );
  }

  Widget _buildAlertsSection(KpiDashboard dashboard, ThemeData theme) {
    // Generar alertas basadas en métricas críticas industriales
    final alerts = <AlertData>[];
    
    for (final metric in dashboard.metrics) {
      // Alertas de stock
      if (metric.id == 'stock_total' && metric.value < 20) {
        alerts.add(AlertData(
          icon: Icons.inventory_2,
          message: 'Stock bajo detectado: ${metric.value.toInt()} productos',
          severity: AlertSeverity.warning,
          action: 'Revisar inventario',
        ));
      }
      
      // Alertas de OEE
      if (metric.id == 'oee' && metric.value < 75) {
        alerts.add(AlertData(
          icon: Icons.precision_manufacturing,
          message: 'OEE por debajo del objetivo: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.critical,
          action: 'Optimizar producción',
        ));
      }
      
      // Alertas de tiempo de inactividad
      if (metric.id == 'downtime' && metric.value > 15) {
        alerts.add(AlertData(
          icon: Icons.warning_amber,
          message: 'Tiempo de inactividad elevado: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.warning,
          action: 'Revisar mantenimiento',
        ));
      }
      
      // Alertas de calidad
      if (metric.id == 'quality_rate' && metric.value < 95) {
        alerts.add(AlertData(
          icon: Icons.verified,
          message: 'Tasa de calidad baja: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.warning,
          action: 'Control de calidad',
        ));
      }
      
      // Alertas de defectos
      if (metric.id == 'defect_rate' && metric.value > 3) {
        alerts.add(AlertData(
          icon: Icons.error_outline,
          message: 'Tasa de defectos alta: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.critical,
          action: 'Revisar proceso',
        ));
      }
      
      // Alertas de utilización de recursos
      if (metric.id == 'resource_utilization' && metric.value < 70) {
        alerts.add(AlertData(
          icon: Icons.people,
          message: 'Utilización de recursos baja: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.info,
          action: 'Optimizar recursos',
        ));
      }
      
      // Alertas de consumo energético
      if (metric.id == 'energy_consumption' && metric.value > 85) {
        alerts.add(AlertData(
          icon: Icons.bolt,
          message: 'Consumo energético alto: ${metric.value.toStringAsFixed(1)}%',
          severity: AlertSeverity.warning,
          action: 'Revisar eficiencia',
        ));
      }
    }
    
    if (alerts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Todas las métricas industriales están dentro de los parámetros normales',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Ordenar alertas por severidad
    alerts.sort((a, b) => b.severity.index.compareTo(a.severity.index));
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Alertas Industriales (${alerts.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...alerts.map((alert) => Container(
              margin: const EdgeInsets.only(bottom: 8.0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getAlertColor(alert.severity, theme).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getAlertColor(alert.severity, theme).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    alert.icon,
                    color: _getAlertColor(alert.severity, theme),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.action,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getAlertColor(alert.severity, theme),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
  
  Color _getAlertColor(AlertSeverity severity, ThemeData theme) {
    switch (severity) {
      case AlertSeverity.critical:
        return theme.colorScheme.error;
      case AlertSeverity.warning:
        return Colors.orange;
      case AlertSeverity.info:
        return theme.colorScheme.primary;
    }
  }

  Widget _buildQuickNavigationSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acceso Rápido',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.folder,
                    label: 'Proyectos',
                    color: Colors.blue,
                    onTap: () => context.go('/projects'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.view_kanban,
                    label: 'Kanban',
                    color: Colors.green,
                    onTap: () => context.go('/kanban'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.people,
                    label: 'Recursos',
                    color: Colors.orange,
                    onTap: () => context.go('/resources'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.bar_chart,
                    label: 'Reportes',
                    color: Colors.purple,
                    onTap: () => context.go('/reports'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.analytics,
                    label: 'Gráficos',
                    color: Colors.teal,
                    onTap: () => context.go('/performance-charts'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.speed,
                    label: 'Eficiencia',
                    color: Colors.indigo,
                    onTap: () => context.go('/efficiency-indicators'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.calendar_today,
                    label: 'Calendario',
                    color: Colors.red,
                    onTap: () => context.go('/production-calendar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickNavButton(
                    icon: Icons.notifications,
                    label: 'Notificaciones',
                    color: Colors.orange,
                    onTap: () => context.go('/notifications'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickNavButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'Error al cargar el dashboard',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text(
            'No se pudieron cargar los datos del dashboard',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _refreshData,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  void _showMetricDetails(KpiMetric metric) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(metric.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Valor actual: ${metric.formattedValue}'),
            const SizedBox(height: 8),
            Text('Tipo: ${metric.type.name}'),
            if (metric.changePercentage != null && metric.changePercentage != 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    metric.changePercentage! > 0 ? Icons.trending_up : Icons.trending_down,
                    color: metric.changePercentage! > 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Tendencia: ${metric.changePercentage! > 0 ? 'Positiva' : 'Negativa'}',
                    style: TextStyle(
                      color: metric.changePercentage! > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    final kpiProvider = Provider.of<KpiProvider>(context, listen: false);
    try {
      final exportData = await kpiProvider.exportKpiData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Datos industriales exportados correctamente'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            action: SnackBarAction(
              label: 'Ver Reporte',
              textColor: Theme.of(context).colorScheme.onPrimary,
              onPressed: () {
                _showExportPreview(exportData);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar datos: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
  
  void _showExportPreview(String exportData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.file_download),
            SizedBox(width: 8),
            Text('Reporte de KPIs Industriales'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: SingleChildScrollView(
            child: Text(
              exportData,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              // Aquí se implementaría la descarga real
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Funcionalidad de descarga pendiente de implementar'),
                ),
              );
            },
            child: const Text('Descargar'),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración del Dashboard'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Notificaciones'),
              subtitle: Text('Configurar alertas automáticas'),
            ),
            ListTile(
              leading: Icon(Icons.palette),
              title: Text('Tema'),
              subtitle: Text('Personalizar apariencia'),
            ),
            ListTile(
              leading: Icon(Icons.update),
              title: Text('Actualización automática'),
              subtitle: Text('Frecuencia de actualización de datos'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildCriticalAlertsSection(KpiProvider kpiProvider) {
    final criticalMetrics = kpiProvider.getCriticalMetrics();
    
    return CriticalAlertWidget(
      criticalMetrics: criticalMetrics,
      onViewDetails: () {
        _showCriticalMetricsDialog(criticalMetrics);
      },
    );
  }

  void _showCriticalMetricsDialog(List<KpiMetric> criticalMetrics) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Métricas Críticas'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: criticalMetrics.length,
            itemBuilder: (context, index) {
              final metric = criticalMetrics[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(metric.title),
                  subtitle: Text(
                    '${metric.description}\nValor actual: ${metric.formattedValue}',
                  ),
                  trailing: metric.changePercentage != null
                      ? Icon(
                          metric.changePercentage! > 0
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: metric.changePercentage! > 0
                              ? Colors.green
                              : Colors.red,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(context).pop();
                    _showMetricDetails(metric);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _refreshData();
            },
            child: const Text('Actualizar Datos'),
          ),
        ],
      ),
    );
  }
}