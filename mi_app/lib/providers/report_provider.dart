import 'package:flutter/foundation.dart';
import '../models/report_model.dart';
import '../models/project_model.dart';
import '../models/resource_model.dart';
import '../providers/project_provider.dart';
import '../providers/resource_provider.dart';

class ReportProvider with ChangeNotifier {
  List<Report> _reports = [];
  List<ReportConfig> _reportConfigs = [];
  bool _isGenerating = false;
  
  // Dependencies
  ProjectProvider? _projectProvider;
  ResourceProvider? _resourceProvider;

  // Getters
  List<Report> get reports => _reports;
  List<ReportConfig> get reportConfigs => _reportConfigs;
  bool get isGenerating => _isGenerating;

  // Set dependencies
  void setProjectProvider(ProjectProvider provider) {
    _projectProvider = provider;
  }

  void setResourceProvider(ResourceProvider provider) {
    _resourceProvider = provider;
  }

  // Get reports by type
  List<Report> getReportsByType(ReportType type) {
    return _reports.where((report) => report.type == type).toList()
      ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
  }

  // Get recent reports
  List<Report> get recentReports {
    final sorted = List<Report>.from(_reports)
      ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
    return sorted.take(10).toList();
  }

  // Get report by ID
  Report? getReportById(String id) {
    try {
      return _reports.firstWhere((report) => report.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get config by ID
  ReportConfig? getConfigById(String id) {
    try {
      return _reportConfigs.firstWhere((config) => config.id == id);
    } catch (e) {
      return null;
    }
  }

  // Generate report
  Future<Report> generateReport({
    required ReportType type,
    required ReportPeriod period,
    required DateTime startDate,
    required DateTime endDate,
    Map<String, dynamic> filters = const {},
    String generatedBy = 'system',
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      // Simulate processing time
      await Future.delayed(const Duration(seconds: 2));

      final report = await _generateReportData(
        type: type,
        period: period,
        startDate: startDate,
        endDate: endDate,
        filters: filters,
        generatedBy: generatedBy,
      );

      _reports.add(report);
      notifyListeners();
      return report;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // Generate report from config
  Future<Report> generateReportFromConfig(ReportConfig config) async {
    final now = DateTime.now();
    DateTime startDate, endDate;

    switch (config.period) {
      case ReportPeriod.daily:
        startDate = DateTime(now.year, now.month, now.day);
        endDate = startDate.add(const Duration(days: 1));
        break;
      case ReportPeriod.weekly:
        final weekday = now.weekday;
        startDate = now.subtract(Duration(days: weekday - 1));
        startDate = DateTime(startDate.year, startDate.month, startDate.day);
        endDate = startDate.add(const Duration(days: 7));
        break;
      case ReportPeriod.monthly:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 1);
        break;
      case ReportPeriod.quarterly:
        final quarter = ((now.month - 1) ~/ 3) + 1;
        startDate = DateTime(now.year, (quarter - 1) * 3 + 1, 1);
        endDate = DateTime(now.year, quarter * 3 + 1, 1);
        break;
      case ReportPeriod.yearly:
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year + 1, 1, 1);
        break;
      case ReportPeriod.custom:
        // Use last 30 days as default
        endDate = now;
        startDate = now.subtract(const Duration(days: 30));
        break;
    }

    final report = await generateReport(
      type: config.type,
      period: config.period,
      startDate: startDate,
      endDate: endDate,
      filters: config.filters,
      generatedBy: 'config-${config.id}',
    );

    // Update config last generated time
    final updatedConfig = config.copyWith(lastGenerated: now);
    final configIndex = _reportConfigs.indexWhere((c) => c.id == config.id);
    if (configIndex != -1) {
      _reportConfigs[configIndex] = updatedConfig;
    }

    return report;
  }

  // Internal method to generate report data
  Future<Report> _generateReportData({
    required ReportType type,
    required ReportPeriod period,
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, dynamic> filters,
    required String generatedBy,
  }) async {
    final reportId = DateTime.now().millisecondsSinceEpoch.toString();
    
    switch (type) {
      case ReportType.projectSummary:
        return _generateProjectSummaryReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
      case ReportType.resourceUtilization:
        return _generateResourceUtilizationReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
      case ReportType.taskProgress:
        return _generateTaskProgressReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
      case ReportType.costAnalysis:
        return _generateCostAnalysisReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
      case ReportType.timeTracking:
        return _generateTimeTrackingReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
      case ReportType.performance:
        return _generatePerformanceReport(
          reportId, period, startDate, endDate, filters, generatedBy,
        );
    }
  }

  // Project Summary Report
  Report _generateProjectSummaryReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    final projects = _projectProvider?.projects ?? [];
    final filteredProjects = projects.where((project) {
      if (project.startDate != null) {
        return project.startDate!.isAfter(startDate) &&
               project.startDate!.isBefore(endDate);
      }
      return true;
    }).toList();

    final totalProjects = filteredProjects.length;
    final completedProjects = filteredProjects
        .where((p) => p.status == ProjectStatus.completed)
        .length;
    final activeProjects = filteredProjects
        .where((p) => p.status == ProjectStatus.inProgress)
        .length;
    final overdueProjects = filteredProjects
        .where((p) => p.isOverdue)
        .length;

    final avgProgress = filteredProjects.isEmpty
        ? 0.0
        : filteredProjects
            .map((p) => p.completionPercentage)
            .reduce((a, b) => a + b) / filteredProjects.length;

    // Status distribution chart
    final statusChart = ReportChart(
      id: '${id}_status_chart',
      title: 'Distribución por Estado',
      type: ChartType.pie,
      data: {
        'labels': ['Completados', 'En Progreso', 'Pendientes', 'Vencidos'],
        'values': [
          completedProjects,
          activeProjects,
          totalProjects - completedProjects - activeProjects - overdueProjects,
          overdueProjects,
        ],
        'colors': ['#4CAF50', '#2196F3', '#FF9800', '#F44336'],
      },
    );

    // Progress chart
    final progressChart = ReportChart(
      id: '${id}_progress_chart',
      title: 'Progreso de Proyectos',
      type: ChartType.bar,
      data: {
        'labels': filteredProjects.take(10).map((p) => p.name).toList(),
        'values': filteredProjects.take(10).map((p) => p.completionPercentage).toList(),
        'colors': ['#2196F3'],
      },
    );

    // Projects table
    final projectsTable = ReportTable(
      id: '${id}_projects_table',
      title: 'Detalle de Proyectos',
      headers: ['Proyecto', 'Estado', 'Progreso', 'Fecha Inicio', 'Fecha Fin'],
      rows: filteredProjects.map((project) => [
        project.name,
        project.status.name,
        '${project.completionPercentage.toStringAsFixed(1)}%',
        project.startDate?.toString().split(' ')[0] ?? 'N/A',
        project.endDate?.toString().split(' ')[0] ?? 'N/A',
      ]).toList(),
    );

    final summary = ReportSummary(
      metrics: {
        'totalProjects': totalProjects,
        'completedProjects': completedProjects,
        'activeProjects': activeProjects,
        'overdueProjects': overdueProjects,
        'averageProgress': avgProgress,
      },
      keyInsights: [
        'Se completaron $completedProjects de $totalProjects proyectos',
        'El progreso promedio es ${avgProgress.toStringAsFixed(1)}%',
        if (overdueProjects > 0) '$overdueProjects proyectos están vencidos',
      ],
      recommendations: [
        if (overdueProjects > 0) 'Revisar proyectos vencidos y reprogramar',
        if (avgProgress < 50) 'Acelerar el progreso de proyectos activos',
        'Mantener seguimiento regular del progreso',
      ],
      kpis: {
        'completion_rate': totalProjects > 0 ? (completedProjects / totalProjects) * 100 : 0,
        'on_time_rate': totalProjects > 0 ? ((totalProjects - overdueProjects) / totalProjects) * 100 : 0,
        'average_progress': avgProgress,
      },
    );

    return Report(
      id: id,
      title: 'Resumen de Proyectos',
      description: 'Análisis general del estado y progreso de proyectos',
      type: ReportType.projectSummary,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {
        'projects': filteredProjects.map((p) => p.toJson()).toList(),
      },
      charts: [statusChart, progressChart],
      tables: [projectsTable],
      summary: summary,
    );
  }

  // Resource Utilization Report
  Report _generateResourceUtilizationReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    final resources = _resourceProvider?.resources ?? [];
    final assignments = _resourceProvider?.assignments ?? [];
    
    final activeAssignments = assignments.where((assignment) {
      return assignment.assignedFrom.isBefore(endDate) &&
             assignment.assignedTo.isAfter(startDate);
    }).toList();

    final utilizationByType = <String, double>{};
    final utilizationByResource = <String, double>{};
    
    for (final type in ResourceType.values) {
      final typeResources = resources.where((r) => r.type == type).toList();
      if (typeResources.isNotEmpty) {
        final totalUtilization = typeResources
            .map((r) => _resourceProvider?.getResourceUtilization(r.id) ?? 0.0)
            .reduce((a, b) => a + b);
        utilizationByType[type.name] = totalUtilization / typeResources.length;
      }
    }

    for (final resource in resources) {
      utilizationByResource[resource.name] = 
          _resourceProvider?.getResourceUtilization(resource.id) ?? 0.0;
    }

    // Utilization by type chart
    final typeChart = ReportChart(
      id: '${id}_type_chart',
      title: 'Utilización por Tipo de Recurso',
      type: ChartType.bar,
      data: {
        'labels': utilizationByType.keys.toList(),
        'values': utilizationByType.values.toList(),
        'colors': ['#4CAF50', '#2196F3', '#FF9800'],
      },
    );

    // Resource utilization table
    final utilizationTable = ReportTable(
      id: '${id}_utilization_table',
      title: 'Utilización de Recursos',
      headers: ['Recurso', 'Tipo', 'Estado', 'Utilización %', 'Costo/Hora'],
      rows: resources.map((resource) => [
        resource.name,
        resource.typeDisplayName,
        resource.statusDisplayName,
        '${(_resourceProvider?.getResourceUtilization(resource.id) ?? 0.0).toStringAsFixed(1)}%',
        'S/${resource.costPerHour.toStringAsFixed(2)}',
      ]).toList(),
    );

    final totalResources = resources.length;
    final availableResources = resources.where((r) => r.isAvailable).length;
    final assignedResources = resources.where((r) => r.isAssigned).length;
    final avgUtilization = utilizationByResource.values.isEmpty
        ? 0.0
        : utilizationByResource.values.reduce((a, b) => a + b) / utilizationByResource.length;

    final summary = ReportSummary(
      metrics: {
        'totalResources': totalResources,
        'availableResources': availableResources,
        'assignedResources': assignedResources,
        'averageUtilization': avgUtilization,
        'activeAssignments': activeAssignments.length,
      },
      keyInsights: [
        'Utilización promedio: ${avgUtilization.toStringAsFixed(1)}%',
        '$assignedResources de $totalResources recursos están asignados',
        '${activeAssignments.length} asignaciones activas',
      ],
      recommendations: [
        if (avgUtilization < 60) 'Optimizar la asignación de recursos',
        if (availableResources > assignedResources) 'Considerar reasignar recursos disponibles',
        'Revisar recursos con baja utilización',
      ],
      kpis: {
        'utilization_rate': avgUtilization,
        'assignment_rate': totalResources > 0 ? (assignedResources / totalResources) * 100 : 0,
        'availability_rate': totalResources > 0 ? (availableResources / totalResources) * 100 : 0,
      },
    );

    return Report(
      id: id,
      title: 'Utilización de Recursos',
      description: 'Análisis de la utilización y asignación de recursos',
      type: ReportType.resourceUtilization,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {
        'resources': resources.map((r) => r.toJson()).toList(),
        'assignments': activeAssignments.map((a) => a.toJson()).toList(),
      },
      charts: [typeChart],
      tables: [utilizationTable],
      summary: summary,
    );
  }

  // Task Progress Report
  Report _generateTaskProgressReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    final projects = _projectProvider?.projects ?? [];
    final allTasks = projects.expand((p) => p.tasks).toList();
    
    final filteredTasks = allTasks.where((task) {
      return task.createdAt.isAfter(startDate) &&
             task.createdAt.isBefore(endDate);
    }).toList();

    final totalTasks = filteredTasks.length;
    final completedTasks = filteredTasks
        .where((t) => t.status == TaskStatus.completed)
        .length;
    final inProgressTasks = filteredTasks
        .where((t) => t.status == TaskStatus.inProgress)
        .length;
    final pendingTasks = filteredTasks
        .where((t) => t.status == TaskStatus.pending)
        .length;

    // Task status chart
    final statusChart = ReportChart(
      id: '${id}_task_status_chart',
      title: 'Estado de Tareas',
      type: ChartType.pie,
      data: {
        'labels': ['Completadas', 'En Progreso', 'Pendientes'],
        'values': [completedTasks, inProgressTasks, pendingTasks],
        'colors': ['#4CAF50', '#2196F3', '#FF9800'],
      },
    );

    // Tasks by priority chart
    final priorityChart = ReportChart(
      id: '${id}_priority_chart',
      title: 'Tareas por Prioridad',
      type: ChartType.bar,
      data: {
        'labels': ['Alta', 'Media', 'Baja'],
        'values': [
          filteredTasks.where((t) => t.priority == Priority.high).length,
          filteredTasks.where((t) => t.priority == Priority.medium).length,
          filteredTasks.where((t) => t.priority == Priority.low).length,
        ],
        'colors': ['#F44336', '#FF9800', '#4CAF50'],
      },
    );

    // Tasks table
    final tasksTable = ReportTable(
      id: '${id}_tasks_table',
      title: 'Detalle de Tareas',
      headers: ['Tarea', 'Proyecto', 'Estado', 'Prioridad', 'Asignado a'],
      rows: filteredTasks.take(50).map((task) => [
        task.title,
        projects.firstWhere((p) => p.tasks.contains(task), orElse: () => projects.first).name,
        task.status.name,
        task.priority.name,
        task.assigneeName ?? 'Sin asignar',
      ]).toList(),
    );

    final completionRate = totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0.0;

    final summary = ReportSummary(
      metrics: {
        'totalTasks': totalTasks,
        'completedTasks': completedTasks,
        'inProgressTasks': inProgressTasks,
        'pendingTasks': pendingTasks,
        'completionRate': completionRate,
      },
      keyInsights: [
        'Se completaron $completedTasks de $totalTasks tareas',
        'Tasa de finalización: ${completionRate.toStringAsFixed(1)}%',
        '$inProgressTasks tareas en progreso',
      ],
      recommendations: [
        if (completionRate < 70) 'Mejorar la gestión de tareas',
        if (pendingTasks > inProgressTasks) 'Priorizar tareas pendientes',
        'Revisar tareas de alta prioridad',
      ],
      kpis: {
        'completion_rate': completionRate,
        'productivity_rate': totalTasks > 0 ? (completedTasks + inProgressTasks) / totalTasks * 100 : 0,
        'pending_rate': totalTasks > 0 ? (pendingTasks / totalTasks) * 100 : 0,
      },
    );

    return Report(
      id: id,
      title: 'Progreso de Tareas',
      description: 'Análisis del progreso y estado de las tareas',
      type: ReportType.taskProgress,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {
        'tasks': filteredTasks.map((t) => t.toJson()).toList(),
      },
      charts: [statusChart, priorityChart],
      tables: [tasksTable],
      summary: summary,
    );
  }

  // Cost Analysis Report
  Report _generateCostAnalysisReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    final projects = _projectProvider?.projects ?? [];
    final resources = _resourceProvider?.resources ?? [];
    
    final totalProjectBudget = projects
        .where((p) => p.budget != null)
        .fold(0.0, (sum, p) => sum + p.budget!);
    
    final totalActualCost = projects
        .where((p) => p.actualCost != null)
        .fold(0.0, (sum, p) => sum + p.actualCost!);
    
    final totalResourceCost = resources
        .fold(0.0, (sum, r) => sum + r.costPerHour);

    // Cost breakdown chart
    final costChart = ReportChart(
      id: '${id}_cost_chart',
      title: 'Análisis de Costos',
      type: ChartType.bar,
      data: {
        'labels': ['Presupuesto', 'Costo Real', 'Costo Recursos'],
        'values': [totalProjectBudget, totalActualCost, totalResourceCost],
        'colors': ['#4CAF50', '#FF9800', '#2196F3'],
      },
    );

    // Project costs table
    final costsTable = ReportTable(
      id: '${id}_costs_table',
      title: 'Costos por Proyecto',
      headers: ['Proyecto', 'Presupuesto', 'Costo Real', 'Variación', 'Estado'],
      rows: projects.where((p) => p.budget != null).map((project) {
        final budget = project.budget ?? 0.0;
        final actual = project.actualCost ?? 0.0;
        final variance = actual - budget;
        return [
          project.name,
          'S/${budget.toStringAsFixed(2)}',
          'S/${actual.toStringAsFixed(2)}',
          'S/${variance.toStringAsFixed(2)}',
          variance > 0 ? 'Sobre presupuesto' : 'Dentro del presupuesto',
        ];
      }).toList(),
    );

    final budgetVariance = totalProjectBudget > 0 
        ? ((totalActualCost - totalProjectBudget) / totalProjectBudget) * 100
        : 0.0;

    final summary = ReportSummary(
      metrics: {
        'totalBudget': totalProjectBudget,
        'totalActualCost': totalActualCost,
        'totalResourceCost': totalResourceCost,
        'budgetVariance': budgetVariance,
      },
      keyInsights: [
        'Presupuesto total: S/${totalProjectBudget.toStringAsFixed(2)}',
        'Costo real: S/${totalActualCost.toStringAsFixed(2)}',
        'Variación: ${budgetVariance.toStringAsFixed(1)}%',
      ],
      recommendations: [
        if (budgetVariance > 10) 'Revisar proyectos que exceden el presupuesto',
        if (budgetVariance < -10) 'Analizar oportunidades de optimización',
        'Mantener seguimiento regular de costos',
      ],
      kpis: {
        'budget_variance': budgetVariance.abs(),
        'cost_efficiency': totalProjectBudget > 0 ? (totalProjectBudget / totalActualCost) * 100 : 0,
        'resource_cost_ratio': totalActualCost > 0 ? (totalResourceCost / totalActualCost) * 100 : 0,
      },
    );

    return Report(
      id: id,
      title: 'Análisis de Costos',
      description: 'Análisis detallado de presupuestos y costos reales',
      type: ReportType.costAnalysis,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {
        'projects': projects.map((p) => p.toJson()).toList(),
        'resources': resources.map((r) => r.toJson()).toList(),
      },
      charts: [costChart],
      tables: [costsTable],
      summary: summary,
    );
  }

  // Time Tracking Report
  Report _generateTimeTrackingReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    // Placeholder implementation - would integrate with actual time tracking data
    final summary = ReportSummary(
      metrics: {
        'totalHours': 0.0,
        'billableHours': 0.0,
        'efficiency': 0.0,
      },
      keyInsights: ['Reporte de seguimiento de tiempo en desarrollo'],
      recommendations: ['Implementar sistema de seguimiento de tiempo'],
      kpis: {
        'time_efficiency': 0.0,
        'billable_ratio': 0.0,
      },
    );

    return Report(
      id: id,
      title: 'Seguimiento de Tiempo',
      description: 'Análisis del tiempo invertido en proyectos y tareas',
      type: ReportType.timeTracking,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {},
      summary: summary,
    );
  }

  // Performance Report
  Report _generatePerformanceReport(
    String id,
    ReportPeriod period,
    DateTime startDate,
    DateTime endDate,
    Map<String, dynamic> filters,
    String generatedBy,
  ) {
    final projects = _projectProvider?.projects ?? [];
    final resources = _resourceProvider?.resources ?? [];
    
    final completedProjects = projects.where((p) => p.status == ProjectStatus.completed).length;
    final onTimeProjects = projects.where((p) => !p.isOverdue).length;
    final totalProjects = projects.length;
    
    final performanceScore = totalProjects > 0 
        ? ((completedProjects + onTimeProjects) / (totalProjects * 2)) * 100
        : 0.0;

    // Performance metrics chart
    final performanceChart = ReportChart(
      id: '${id}_performance_chart',
      title: 'Métricas de Rendimiento',
      type: ChartType.bar,
      data: {
        'labels': ['Proyectos Completados', 'Proyectos a Tiempo', 'Recursos Activos'],
        'values': [completedProjects, onTimeProjects, resources.where((r) => r.isAssigned).length],
        'colors': ['#4CAF50', '#2196F3', '#FF9800'],
      },
    );

    final summary = ReportSummary(
      metrics: {
        'performanceScore': performanceScore,
        'completedProjects': completedProjects,
        'onTimeProjects': onTimeProjects,
        'totalProjects': totalProjects,
      },
      keyInsights: [
        'Puntuación de rendimiento: ${performanceScore.toStringAsFixed(1)}%',
        '$completedProjects proyectos completados',
        '$onTimeProjects proyectos entregados a tiempo',
      ],
      recommendations: [
        if (performanceScore < 70) 'Mejorar la gestión de proyectos',
        if (onTimeProjects < completedProjects) 'Optimizar la planificación de tiempos',
        'Mantener seguimiento continuo del rendimiento',
      ],
      kpis: {
        'performance_score': performanceScore,
        'completion_rate': totalProjects > 0 ? (completedProjects / totalProjects) * 100 : 0,
        'on_time_delivery': totalProjects > 0 ? (onTimeProjects / totalProjects) * 100 : 0,
      },
    );

    return Report(
      id: id,
      title: 'Reporte de Rendimiento',
      description: 'Análisis general del rendimiento organizacional',
      type: ReportType.performance,
      period: period,
      startDate: startDate,
      endDate: endDate,
      generatedAt: DateTime.now(),
      generatedBy: generatedBy,
      data: {
        'projects': projects.map((p) => p.toJson()).toList(),
        'resources': resources.map((r) => r.toJson()).toList(),
      },
      charts: [performanceChart],
      summary: summary,
    );
  }

  // CRUD operations for report configs
  Future<void> addReportConfig(ReportConfig config) async {
    _reportConfigs.add(config);
    notifyListeners();
  }

  Future<void> updateReportConfig(ReportConfig config) async {
    final index = _reportConfigs.indexWhere((c) => c.id == config.id);
    if (index != -1) {
      _reportConfigs[index] = config;
      notifyListeners();
    }
  }

  Future<void> deleteReportConfig(String configId) async {
    _reportConfigs.removeWhere((c) => c.id == configId);
    notifyListeners();
  }

  Future<void> deleteReport(String reportId) async {
    _reports.removeWhere((r) => r.id == reportId);
    notifyListeners();
  }

  // Load sample data
  void loadSampleData() {
    final now = DateTime.now();
    
    _reportConfigs = [
      ReportConfig(
        id: '1',
        name: 'Reporte Mensual de Proyectos',
        type: ReportType.projectSummary,
        period: ReportPeriod.monthly,
        autoGenerate: true,
        schedule: '0 0 1 * *', // First day of each month
        recipients: ['admin@company.com'],
        createdAt: now.subtract(const Duration(days: 30)),
        lastGenerated: now.subtract(const Duration(days: 5)),
      ),
      ReportConfig(
        id: '2',
        name: 'Utilización Semanal de Recursos',
        type: ReportType.resourceUtilization,
        period: ReportPeriod.weekly,
        autoGenerate: true,
        schedule: '0 0 * * 1', // Every Monday
        recipients: ['manager@company.com'],
        createdAt: now.subtract(const Duration(days: 14)),
        lastGenerated: now.subtract(const Duration(days: 2)),
      ),
    ];

    notifyListeners();
  }

  // Export/Import functionality
  Map<String, dynamic> exportData() {
    return {
      'reports': _reports.map((r) => r.toJson()).toList(),
      'reportConfigs': _reportConfigs.map((c) => c.toJson()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  void importData(Map<String, dynamic> data) {
    try {
      _reports = (data['reports'] as List? ?? [])
          .map((json) => Report.fromJson(json))
          .toList();
      
      _reportConfigs = (data['reportConfigs'] as List? ?? [])
          .map((json) => ReportConfig.fromJson(json))
          .toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error importing report data: $e');
    }
  }
}