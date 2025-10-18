import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../widgets/report_chart_widget.dart';

class ReportDetailScreen extends StatefulWidget {
  final Report report;

  const ReportDetailScreen({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _getTabCount(),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int _getTabCount() {
    int count = 1; // Summary tab always present
    if (widget.report.charts.isNotEmpty) count++;
    if (widget.report.tables.isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.report.title),
        backgroundColor: _getTypeColor(widget.report.type),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareReport,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportReport,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: _buildTabs(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _buildTabViews(),
      ),
    );
  }

  List<Tab> _buildTabs() {
    final tabs = <Tab>[
      const Tab(icon: Icon(Icons.summarize), text: 'Resumen'),
    ];
    
    if (widget.report.charts.isNotEmpty) {
      tabs.add(const Tab(icon: Icon(Icons.bar_chart), text: 'Gráficos'));
    }
    
    if (widget.report.tables.isNotEmpty) {
      tabs.add(const Tab(icon: Icon(Icons.table_chart), text: 'Tablas'));
    }
    
    return tabs;
  }

  List<Widget> _buildTabViews() {
    final views = <Widget>[
      _buildSummaryTab(),
    ];
    
    if (widget.report.charts.isNotEmpty) {
      views.add(_buildChartsTab());
    }
    
    if (widget.report.tables.isNotEmpty) {
      views.add(_buildTablesTab());
    }
    
    return views;
  }

  Widget _buildSummaryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Report Header
          _buildReportHeader(),
          const SizedBox(height: 24),
          
          // Key Metrics
          if (widget.report.summary.metrics.isNotEmpty) ...[
            _buildMetricsSection(),
            const SizedBox(height: 24),
          ],
          
          // Key Insights
          if (widget.report.summary.keyInsights.isNotEmpty) ...[
            _buildInsightsSection(),
            const SizedBox(height: 24),
          ],
          
          // Recommendations
          if (widget.report.summary.recommendations.isNotEmpty) ...[
            _buildRecommendationsSection(),
            const SizedBox(height: 24),
          ],
          
          // KPIs
          if (widget.report.summary.kpis.isNotEmpty) ...[
            _buildKPIsSection(),
            const SizedBox(height: 24),
          ],
          
          // Report Info
          _buildReportInfo(),
        ],
      ),
    );
  }

  Widget _buildChartsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.report.charts.length,
      itemBuilder: (context, index) {
        final chart = widget.report.charts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ReportChartWidget(
            chart: chart,
            height: 250,
          ),
        );
      },
    );
  }

  Widget _buildTablesTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.report.tables.length,
      itemBuilder: (context, index) {
        final table = widget.report.tables[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildTableCard(table),
        );
      },
    );
  }

  Widget _buildReportHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTypeColor(widget.report.type).withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(widget.report.type),
                    color: _getTypeColor(widget.report.type),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.report.title,
                        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getTypeDisplayName(widget.report.type),
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          color: _getTypeColor(widget.report.type),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (widget.report.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                widget.report.description,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: Colors.grey[700],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoChip(
                  Icons.calendar_today,
                  _getPeriodDisplayName(widget.report.period),
                  Colors.blue,
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  Icons.date_range,
                  '${_formatDate(widget.report.startDate)} - ${_formatDate(widget.report.endDate)}',
                  Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsSection() {
    final metrics = widget.report.summary.metrics;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Métricas Clave',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: metrics.length,
              itemBuilder: (context, index) {
                final entry = metrics.entries.elementAt(index);
                return _buildMetricCard(entry.key, entry.value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String key, dynamic value) {
    String displayValue;
    String unit = '';
    
    if (value is double) {
      if (key.contains('Rate') || key.contains('Percentage') || key.contains('Utilization')) {
        displayValue = value.toStringAsFixed(1);
        unit = '%';
      } else {
        displayValue = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
      }
    } else if (value is int) {
      displayValue = value.toString();
    } else {
      displayValue = value.toString();
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$displayValue$unit',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: _getTypeColor(widget.report.type),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatMetricKey(key),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsSection() {
    final insights = widget.report.summary.keyInsights;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Insights Clave',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...insights.map((insight) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.blue[600],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      insight,
                      style: Theme.of(context).textTheme.bodyLarge!,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    final recommendations = widget.report.summary.recommendations;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recomendaciones',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...recommendations.map((recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Colors.orange[700],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        recommendation,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIsSection() {
    final kpis = widget.report.summary.kpis;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Indicadores Clave (KPIs)',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...kpis.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildKPIItem(entry.key, entry.value),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIItem(String key, dynamic value) {
    final displayValue = value is double 
        ? value.toStringAsFixed(1)
        : value.toString();
    
    final percentage = value is double ? value : 0.0;
    final normalizedPercentage = (percentage / 100).clamp(0.0, 1.0);
    
    Color getKPIColor(double value) {
      if (value >= 80) return Colors.green;
      if (value >= 60) return Colors.orange;
      return Colors.red;
    }
    
    final color = getKPIColor(percentage);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatMetricKey(key),
              style: Theme.of(context).textTheme.titleMedium!,
            ),
            Text(
              '$displayValue${value is double ? '%' : ''}',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: normalizedPercentage,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Widget _buildReportInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Reporte',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('ID del Reporte', widget.report.id),
            _buildInfoRow('Generado el', _formatDateTime(widget.report.generatedAt)),
            _buildInfoRow('Generado por', widget.report.generatedBy),
            _buildInfoRow('Período', _getPeriodDisplayName(widget.report.period)),
            _buildInfoRow('Fecha de inicio', _formatDate(widget.report.startDate)),
            _buildInfoRow('Fecha de fin', _formatDate(widget.report.endDate)),
            if (widget.report.charts.isNotEmpty)
              _buildInfoRow('Gráficos', '${widget.report.charts.length}'),
            if (widget.report.tables.isNotEmpty)
              _buildInfoRow('Tablas', '${widget.report.tables.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(ReportTable table) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              table.title,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: table.headers.map((header) => DataColumn(
                  label: Text(
                    header,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                )).toList(),
                rows: table.rows.take(50).map((row) => DataRow(
                  cells: row.map((cell) => DataCell(
                    Text(cell.toString()),
                  )).toList(),
                )).toList(),
              ),
            ),
            if (table.rows.length > 50)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Mostrando 50 de ${table.rows.length} filas',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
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

  String _formatMetricKey(String key) {
    switch (key) {
      case 'totalProjects':
        return 'Total de Proyectos';
      case 'completedProjects':
        return 'Proyectos Completados';
      case 'activeProjects':
        return 'Proyectos Activos';
      case 'overdueProjects':
        return 'Proyectos Vencidos';
      case 'averageProgress':
        return 'Progreso Promedio';
      case 'totalResources':
        return 'Total de Recursos';
      case 'availableResources':
        return 'Recursos Disponibles';
      case 'assignedResources':
        return 'Recursos Asignados';
      case 'averageUtilization':
        return 'Utilización Promedio';
      case 'totalTasks':
        return 'Total de Tareas';
      case 'completedTasks':
        return 'Tareas Completadas';
      case 'completionRate':
        return 'Tasa de Finalización';
      case 'totalBudget':
        return 'Presupuesto Total';
      case 'totalActualCost':
        return 'Costo Real Total';
      case 'budgetVariance':
        return 'Variación de Presupuesto';
      case 'performanceScore':
        return 'Puntuación de Rendimiento';
      case 'completion_rate':
        return 'Tasa de Finalización';
      case 'on_time_rate':
        return 'Tasa de Entrega a Tiempo';
      case 'utilization_rate':
        return 'Tasa de Utilización';
      case 'assignment_rate':
        return 'Tasa de Asignación';
      case 'availability_rate':
        return 'Tasa de Disponibilidad';
      default:
        return key;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _shareReport() {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de compartir en desarrollo'),
      ),
    );
  }

  void _exportReport() {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de exportar en desarrollo'),
      ),
    );
  }
}