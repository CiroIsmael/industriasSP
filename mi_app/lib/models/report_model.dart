import 'package:flutter/foundation.dart';

enum ReportType {
  projectSummary,
  resourceUtilization,
  taskProgress,
  costAnalysis,
  timeTracking,
  performance,
}

enum ReportPeriod {
  daily,
  weekly,
  monthly,
  quarterly,
  yearly,
  custom,
}

enum ChartType {
  bar,
  line,
  pie,
  area,
  scatter,
}

class Report {
  final String id;
  final String title;
  final String description;
  final ReportType type;
  final ReportPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime generatedAt;
  final String generatedBy;
  final Map<String, dynamic> data;
  final Map<String, dynamic> filters;
  final List<ReportChart> charts;
  final List<ReportTable> tables;
  final ReportSummary summary;

  const Report({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.generatedAt,
    required this.generatedBy,
    required this.data,
    this.filters = const {},
    this.charts = const [],
    this.tables = const [],
    required this.summary,
  });

  Report copyWith({
    String? id,
    String? title,
    String? description,
    ReportType? type,
    ReportPeriod? period,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? generatedAt,
    String? generatedBy,
    Map<String, dynamic>? data,
    Map<String, dynamic>? filters,
    List<ReportChart>? charts,
    List<ReportTable>? tables,
    ReportSummary? summary,
  }) {
    return Report(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      generatedAt: generatedAt ?? this.generatedAt,
      generatedBy: generatedBy ?? this.generatedBy,
      data: data ?? this.data,
      filters: filters ?? this.filters,
      charts: charts ?? this.charts,
      tables: tables ?? this.tables,
      summary: summary ?? this.summary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'period': period.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'generatedAt': generatedAt.toIso8601String(),
      'generatedBy': generatedBy,
      'data': data,
      'filters': filters,
      'charts': charts.map((c) => c.toJson()).toList(),
      'tables': tables.map((t) => t.toJson()).toList(),
      'summary': summary.toJson(),
    };
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: ReportType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ReportType.projectSummary,
      ),
      period: ReportPeriod.values.firstWhere(
        (e) => e.name == json['period'],
        orElse: () => ReportPeriod.monthly,
      ),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      generatedAt: DateTime.parse(json['generatedAt']),
      generatedBy: json['generatedBy'],
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      filters: Map<String, dynamic>.from(json['filters'] ?? {}),
      charts: (json['charts'] as List? ?? [])
          .map((c) => ReportChart.fromJson(c))
          .toList(),
      tables: (json['tables'] as List? ?? [])
          .map((t) => ReportTable.fromJson(t))
          .toList(),
      summary: ReportSummary.fromJson(json['summary']),
    );
  }

  String get typeDisplayName {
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

  String get periodDisplayName {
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

  Duration get duration => endDate.difference(startDate);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Report && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Report(id: $id, title: $title, type: $type, period: $period)';
  }
}

class ReportChart {
  final String id;
  final String title;
  final ChartType type;
  final Map<String, dynamic> data;
  final Map<String, dynamic> options;

  const ReportChart({
    required this.id,
    required this.title,
    required this.type,
    required this.data,
    this.options = const {},
  });

  ReportChart copyWith({
    String? id,
    String? title,
    ChartType? type,
    Map<String, dynamic>? data,
    Map<String, dynamic>? options,
  }) {
    return ReportChart(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      data: data ?? this.data,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'data': data,
      'options': options,
    };
  }

  factory ReportChart.fromJson(Map<String, dynamic> json) {
    return ReportChart(
      id: json['id'],
      title: json['title'],
      type: ChartType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ChartType.bar,
      ),
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      options: Map<String, dynamic>.from(json['options'] ?? {}),
    );
  }

  String get typeDisplayName {
    switch (type) {
      case ChartType.bar:
        return 'Gráfico de Barras';
      case ChartType.line:
        return 'Gráfico de Líneas';
      case ChartType.pie:
        return 'Gráfico Circular';
      case ChartType.area:
        return 'Gráfico de Área';
      case ChartType.scatter:
        return 'Gráfico de Dispersión';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReportChart && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class ReportTable {
  final String id;
  final String title;
  final List<String> headers;
  final List<List<dynamic>> rows;
  final Map<String, dynamic> options;

  const ReportTable({
    required this.id,
    required this.title,
    required this.headers,
    required this.rows,
    this.options = const {},
  });

  ReportTable copyWith({
    String? id,
    String? title,
    List<String>? headers,
    List<List<dynamic>>? rows,
    Map<String, dynamic>? options,
  }) {
    return ReportTable(
      id: id ?? this.id,
      title: title ?? this.title,
      headers: headers ?? this.headers,
      rows: rows ?? this.rows,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'headers': headers,
      'rows': rows,
      'options': options,
    };
  }

  factory ReportTable.fromJson(Map<String, dynamic> json) {
    return ReportTable(
      id: json['id'],
      title: json['title'],
      headers: List<String>.from(json['headers'] ?? []),
      rows: (json['rows'] as List? ?? [])
          .map((row) => List<dynamic>.from(row))
          .toList(),
      options: Map<String, dynamic>.from(json['options'] ?? {}),
    );
  }

  int get rowCount => rows.length;
  int get columnCount => headers.length;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReportTable && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class ReportSummary {
  final Map<String, dynamic> metrics;
  final List<String> keyInsights;
  final List<String> recommendations;
  final Map<String, double> kpis;

  const ReportSummary({
    required this.metrics,
    this.keyInsights = const [],
    this.recommendations = const [],
    this.kpis = const {},
  });

  ReportSummary copyWith({
    Map<String, dynamic>? metrics,
    List<String>? keyInsights,
    List<String>? recommendations,
    Map<String, double>? kpis,
  }) {
    return ReportSummary(
      metrics: metrics ?? this.metrics,
      keyInsights: keyInsights ?? this.keyInsights,
      recommendations: recommendations ?? this.recommendations,
      kpis: kpis ?? this.kpis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'metrics': metrics,
      'keyInsights': keyInsights,
      'recommendations': recommendations,
      'kpis': kpis,
    };
  }

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    return ReportSummary(
      metrics: Map<String, dynamic>.from(json['metrics'] ?? {}),
      keyInsights: List<String>.from(json['keyInsights'] ?? []),
      recommendations: List<String>.from(json['recommendations'] ?? []),
      kpis: Map<String, double>.from(
        (json['kpis'] as Map? ?? {}).map(
          (key, value) => MapEntry(key.toString(), (value as num).toDouble()),
        ),
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReportSummary &&
        mapEquals(other.metrics, metrics) &&
        listEquals(other.keyInsights, keyInsights) &&
        listEquals(other.recommendations, recommendations) &&
        mapEquals(other.kpis, kpis);
  }

  @override
  int get hashCode => Object.hash(
        metrics,
        keyInsights,
        recommendations,
        kpis,
      );
}

// Clase para configuración de reportes
class ReportConfig {
  final String id;
  final String name;
  final ReportType type;
  final ReportPeriod period;
  final Map<String, dynamic> filters;
  final List<String> includedMetrics;
  final List<ChartType> chartTypes;
  final bool autoGenerate;
  final String? schedule; // Cron expression for auto-generation
  final List<String> recipients;
  final DateTime createdAt;
  final DateTime? lastGenerated;

  const ReportConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.period,
    this.filters = const {},
    this.includedMetrics = const [],
    this.chartTypes = const [],
    this.autoGenerate = false,
    this.schedule,
    this.recipients = const [],
    required this.createdAt,
    this.lastGenerated,
  });

  ReportConfig copyWith({
    String? id,
    String? name,
    ReportType? type,
    ReportPeriod? period,
    Map<String, dynamic>? filters,
    List<String>? includedMetrics,
    List<ChartType>? chartTypes,
    bool? autoGenerate,
    String? schedule,
    List<String>? recipients,
    DateTime? createdAt,
    DateTime? lastGenerated,
  }) {
    return ReportConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      period: period ?? this.period,
      filters: filters ?? this.filters,
      includedMetrics: includedMetrics ?? this.includedMetrics,
      chartTypes: chartTypes ?? this.chartTypes,
      autoGenerate: autoGenerate ?? this.autoGenerate,
      schedule: schedule ?? this.schedule,
      recipients: recipients ?? this.recipients,
      createdAt: createdAt ?? this.createdAt,
      lastGenerated: lastGenerated ?? this.lastGenerated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'period': period.name,
      'filters': filters,
      'includedMetrics': includedMetrics,
      'chartTypes': chartTypes.map((c) => c.name).toList(),
      'autoGenerate': autoGenerate,
      'schedule': schedule,
      'recipients': recipients,
      'createdAt': createdAt.toIso8601String(),
      'lastGenerated': lastGenerated?.toIso8601String(),
    };
  }

  factory ReportConfig.fromJson(Map<String, dynamic> json) {
    return ReportConfig(
      id: json['id'],
      name: json['name'],
      type: ReportType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ReportType.projectSummary,
      ),
      period: ReportPeriod.values.firstWhere(
        (e) => e.name == json['period'],
        orElse: () => ReportPeriod.monthly,
      ),
      filters: Map<String, dynamic>.from(json['filters'] ?? {}),
      includedMetrics: List<String>.from(json['includedMetrics'] ?? []),
      chartTypes: (json['chartTypes'] as List? ?? [])
          .map((c) => ChartType.values.firstWhere(
                (e) => e.name == c,
                orElse: () => ChartType.bar,
              ))
          .toList(),
      autoGenerate: json['autoGenerate'] ?? false,
      schedule: json['schedule'],
      recipients: List<String>.from(json['recipients'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      lastGenerated: json['lastGenerated'] != null
          ? DateTime.parse(json['lastGenerated'])
          : null,
    );
  }

  bool get isOverdue {
    if (!autoGenerate || lastGenerated == null) return false;
    
    final now = DateTime.now();
    switch (period) {
      case ReportPeriod.daily:
        return now.difference(lastGenerated!).inDays >= 1;
      case ReportPeriod.weekly:
        return now.difference(lastGenerated!).inDays >= 7;
      case ReportPeriod.monthly:
        return now.difference(lastGenerated!).inDays >= 30;
      case ReportPeriod.quarterly:
        return now.difference(lastGenerated!).inDays >= 90;
      case ReportPeriod.yearly:
        return now.difference(lastGenerated!).inDays >= 365;
      case ReportPeriod.custom:
        return false; // Custom logic needed
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReportConfig && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ReportConfig(id: $id, name: $name, type: $type, period: $period)';
  }
}