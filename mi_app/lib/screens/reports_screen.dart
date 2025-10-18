import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/report_model.dart';
import '../providers/report_provider.dart';
import '../providers/project_provider.dart';
import '../providers/resource_provider.dart';
import '../widgets/report_card.dart';
import 'report_detail_screen.dart';
import 'report_config_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ReportType? _selectedType;
  ReportPeriod _selectedPeriod = ReportPeriod.monthly;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Set up dependencies
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reportProvider = Provider.of<ReportProvider>(context, listen: false);
      final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
      final resourceProvider = Provider.of<ResourceProvider>(context, listen: false);
      
      reportProvider.setProjectProvider(projectProvider);
      reportProvider.setResourceProvider(resourceProvider);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.analytics), text: 'Generar'),
            Tab(icon: Icon(Icons.history), text: 'Historial'),
            Tab(icon: Icon(Icons.settings), text: 'Configuración'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<ReportProvider>(context, listen: false).loadSampleData();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGenerateTab(),
          _buildHistoryTab(),
          _buildConfigTab(),
        ],
      ),
    );
  }

  Widget _buildGenerateTab() {
    return Consumer<ReportProvider>(builder: (context, reportProvider, child) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Stats
            _buildQuickStats(reportProvider),
            const SizedBox(height: 24),
            
            // Report Generation Form
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generar Nuevo Reporte',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    
                    // Report Type Selection
                    Text(
                      'Tipo de Reporte',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ReportType.values.map((type) {
                        final isSelected = _selectedType == type;
                        return FilterChip(
                          label: Text(_getReportTypeDisplayName(type)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedType = selected ? type : null;
                            });
                          },
                          selectedColor: Colors.blue[100],
                          checkmarkColor: Colors.blue[700],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    
                    // Period Selection
                    Text(
                      'Período',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<ReportPeriod>(
                      initialValue: _selectedPeriod,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: ReportPeriod.values.map((period) {
                        return DropdownMenuItem(
                          value: period,
                          child: Text(_getPeriodDisplayName(period)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedPeriod = value;
                            _updateDatesForPeriod(value);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date Range (for custom period)
                    if (_selectedPeriod == ReportPeriod.custom) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Fecha Inicio',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () => _selectDate(context, true),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Fecha Fin',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () => _selectDate(context, false),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Generate Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _selectedType != null && !reportProvider.isGenerating
                            ? () => _generateReport(reportProvider)
                            : null,
                        icon: reportProvider.isGenerating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.analytics),
                        label: Text(
                          reportProvider.isGenerating
                              ? 'Generando...'
                              : 'Generar Reporte',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Recent Reports Preview
            if (reportProvider.recentReports.isNotEmpty) ...[
              Text(
                'Reportes Recientes',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              ...reportProvider.recentReports.take(3).map(
                (report) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ReportCard(
                    report: report,
                    onTap: () => _openReportDetail(report),
                    onDelete: () => _deleteReport(reportProvider, report.id),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildHistoryTab() {
    return Consumer<ReportProvider>(builder: (context, reportProvider, child) {
      final reports = reportProvider.reports;
      
      if (reports.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'No hay reportes generados',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Genera tu primer reporte en la pestaña "Generar"',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      }
      
      return Column(
        children: [
          // Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ReportType?>(
                    initialValue: null,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por tipo',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<ReportType?>(
                        value: null,
                        child: Text('Todos los tipos'),
                      ),
                      ...ReportType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_getReportTypeDisplayName(type)),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      // TODO: Implement filtering
                    },
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.sort),
                  onPressed: () {
                    // TODO: Implement sorting
                  },
                ),
              ],
            ),
          ),
          
          // Reports List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ReportCard(
                    report: report,
                    onTap: () => _openReportDetail(report),
                    onDelete: () => _deleteReport(reportProvider, report.id),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildConfigTab() {
    return Consumer<ReportProvider>(builder: (context, reportProvider, child) {
      final configs = reportProvider.reportConfigs;
      
      return Column(
        children: [
          // Add Config Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => _openConfigScreen(),
              icon: const Icon(Icons.add),
              label: const Text('Nueva Configuración'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
              ),
            ),
          ),
          
          // Configs List
          Expanded(
            child: configs.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.settings_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No hay configuraciones',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Crea configuraciones para generar reportes automáticamente',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: configs.length,
                    itemBuilder: (context, index) {
                      final config = configs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: config.autoGenerate
                                ? Colors.green[100]
                                : Colors.grey[100],
                            child: Icon(
                              config.autoGenerate
                                  ? Icons.schedule
                                  : Icons.schedule_outlined,
                              color: config.autoGenerate
                                  ? Colors.green[700]
                                  : Colors.grey[600],
                            ),
                          ),
                          title: Text(config.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_getReportTypeDisplayName(config.type)),
                              Text(
                                'Período: ${_getPeriodDisplayName(config.period)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (config.lastGenerated != null)
                                Text(
                                  'Último: ${config.lastGenerated!.day}/${config.lastGenerated!.month}/${config.lastGenerated!.year}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'generate',
                                child: const Row(
                                  children: [
                                    Icon(Icons.play_arrow),
                                    SizedBox(width: 8),
                                    Text('Generar Ahora'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'edit',
                                child: const Row(
                                  children: [
                                    Icon(Icons.edit),
                                    SizedBox(width: 8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: const Row(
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
                                case 'generate':
                                  _generateFromConfig(reportProvider, config);
                                  break;
                                case 'edit':
                                  _openConfigScreen(config: config);
                                  break;
                                case 'delete':
                                  _deleteConfig(reportProvider, config.id);
                                  break;
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  Widget _buildQuickStats(ReportProvider reportProvider) {
    final totalReports = reportProvider.reports.length;
    final recentReports = reportProvider.recentReports.length;
    final configs = reportProvider.reportConfigs.length;
    final autoConfigs = reportProvider.reportConfigs
        .where((c) => c.autoGenerate)
        .length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Reportes',
            totalReports.toString(),
            Icons.analytics,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            'Recientes',
            recentReports.toString(),
            Icons.history,
            Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            'Configuraciones',
            configs.toString(),
            Icons.settings,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            'Automáticos',
            autoConfigs.toString(),
            Icons.schedule,
            Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getReportTypeDisplayName(ReportType type) {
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

  void _updateDatesForPeriod(ReportPeriod period) {
    final now = DateTime.now();
    
    switch (period) {
      case ReportPeriod.daily:
        _startDate = DateTime(now.year, now.month, now.day);
        _endDate = _startDate.add(const Duration(days: 1));
        break;
      case ReportPeriod.weekly:
        final weekday = now.weekday;
        _startDate = now.subtract(Duration(days: weekday - 1));
        _startDate = DateTime(_startDate.year, _startDate.month, _startDate.day);
        _endDate = _startDate.add(const Duration(days: 7));
        break;
      case ReportPeriod.monthly:
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 1);
        break;
      case ReportPeriod.quarterly:
        final quarter = ((now.month - 1) ~/ 3) + 1;
        _startDate = DateTime(now.year, (quarter - 1) * 3 + 1, 1);
        _endDate = DateTime(now.year, quarter * 3 + 1, 1);
        break;
      case ReportPeriod.yearly:
        _startDate = DateTime(now.year, 1, 1);
        _endDate = DateTime(now.year + 1, 1, 1);
        break;
      case ReportPeriod.custom:
        // Keep current dates
        break;
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        if (isStartDate) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  Future<void> _generateReport(ReportProvider reportProvider) async {
    if (_selectedType == null) return;
    
    try {
      final report = await reportProvider.generateReport(
        type: _selectedType!,
        period: _selectedPeriod,
        startDate: _startDate,
        endDate: _endDate,
        generatedBy: 'user',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte generado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        
        _openReportDetail(report);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar reporte: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _generateFromConfig(
    ReportProvider reportProvider,
    ReportConfig config,
  ) async {
    try {
      final report = await reportProvider.generateReportFromConfig(config);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte generado desde configuración'),
            backgroundColor: Colors.green,
          ),
        );
        
        _openReportDetail(report);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar reporte: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openReportDetail(Report report) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReportDetailScreen(report: report),
      ),
    );
  }

  void _openConfigScreen({ReportConfig? config}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReportConfigScreen(config: config),
      ),
    );
  }

  Future<void> _deleteReport(ReportProvider reportProvider, String reportId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Reporte'),
        content: const Text('¿Estás seguro de que quieres eliminar este reporte?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await reportProvider.deleteReport(reportId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte eliminado'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _deleteConfig(ReportProvider reportProvider, String configId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Configuración'),
        content: const Text('¿Estás seguro de que quieres eliminar esta configuración?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await reportProvider.deleteReportConfig(configId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configuración eliminada'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
}