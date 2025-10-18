import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Modelo para representar métricas de KPI
class KpiMetric {
  final String id;
  final String title;
  final double value;
  final double? previousValue;
  final String unit;
  final KpiType type;
  final DateTime lastUpdated;
  final bool isPositiveTrend;
  final String? description;

  KpiMetric({
    required this.id,
    required this.title,
    required this.value,
    this.previousValue,
    required this.unit,
    required this.type,
    required this.lastUpdated,
    required this.isPositiveTrend,
    this.description,
  });

  /// Calcula el porcentaje de cambio respecto al valor anterior
  double? get changePercentage {
    if (previousValue == null || previousValue == 0) return null;
    return ((value - previousValue!) / previousValue!) * 100;
  }

  /// Formatea el valor según el tipo de métrica
  String get formattedValue {
    switch (type) {
      case KpiType.currency:
        return NumberFormat.currency(locale: 'es_PE', symbol: 'S/').format(value);
      case KpiType.percentage:
        return '${value.toStringAsFixed(1)}%';
      case KpiType.integer:
        return value.toInt().toString();
      case KpiType.decimal:
        return value.toStringAsFixed(2);
      case KpiType.time:
        return '${value.toStringAsFixed(1)}h';
    }
  }

  /// Formatea el porcentaje de cambio
  String? get formattedChange {
    final change = changePercentage;
    if (change == null) return null;
    final sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(1)}%';
  }

  KpiMetric copyWith({
    String? id,
    String? title,
    double? value,
    double? previousValue,
    String? unit,
    KpiType? type,
    DateTime? lastUpdated,
    bool? isPositiveTrend,
    String? description,
  }) {
    return KpiMetric(
      id: id ?? this.id,
      title: title ?? this.title,
      value: value ?? this.value,
      previousValue: previousValue ?? this.previousValue,
      unit: unit ?? this.unit,
      type: type ?? this.type,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isPositiveTrend: isPositiveTrend ?? this.isPositiveTrend,
      description: description ?? this.description,
    );
  }
}

/// Tipos de métricas KPI
enum KpiType {
  currency,
  percentage,
  integer,
  decimal,
  time,
}

/// Modelo para datos de gráficos
class ChartData {
  final String label;
  final double value;
  final DateTime date;
  final String? category;
  final Color? color;
  final String? formattedValue;

  ChartData({
    required this.label,
    required this.value,
    required this.date,
    this.category,
    this.color,
    this.formattedValue,
  });
}

/// Modelo para el dashboard de KPIs
class KpiDashboard {
  final List<KpiMetric> metrics;
  final List<ChartData> chartData;
  final DateTime lastUpdated;
  final KpiPeriod period;

  KpiDashboard({
    required this.metrics,
    required this.chartData,
    required this.lastUpdated,
    required this.period,
  });

  /// Obtiene métricas por categoría
  List<KpiMetric> getMetricsByCategory(String category) {
    return metrics.where((metric) => metric.id.startsWith(category)).toList();
  }

  /// Obtiene la métrica principal de productividad
  KpiMetric? get productivityMetric {
    return metrics.firstWhere(
      (metric) => metric.id == 'productivity_overall',
      orElse: () => metrics.first,
    );
  }

  KpiDashboard copyWith({
    List<KpiMetric>? metrics,
    List<ChartData>? chartData,
    DateTime? lastUpdated,
    KpiPeriod? period,
  }) {
    return KpiDashboard(
      metrics: metrics ?? this.metrics,
      chartData: chartData ?? this.chartData,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      period: period ?? this.period,
    );
  }
}

/// Períodos de tiempo para filtros
enum KpiPeriod {
  day,
  week,
  month,
  quarter,
  year,
}

extension KpiPeriodExtension on KpiPeriod {
  String get displayName {
    switch (this) {
      case KpiPeriod.day:
        return 'Día';
      case KpiPeriod.week:
        return 'Semana';
      case KpiPeriod.month:
        return 'Mes';
      case KpiPeriod.quarter:
        return 'Trimestre';
      case KpiPeriod.year:
        return 'Año';
    }
  }

  int get days {
    switch (this) {
      case KpiPeriod.day:
        return 1;
      case KpiPeriod.week:
        return 7;
      case KpiPeriod.month:
        return 30;
      case KpiPeriod.quarter:
        return 90;
      case KpiPeriod.year:
        return 365;
    }
  }
}