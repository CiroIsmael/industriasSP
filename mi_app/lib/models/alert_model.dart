import 'package:flutter/material.dart';

/// Severidad de las alertas industriales
enum AlertSeverity {
  info,
  warning,
  critical,
}

/// Modelo para alertas del dashboard industrial
class AlertData {
  final IconData icon;
  final String message;
  final AlertSeverity severity;
  final String action;
  final DateTime timestamp;
  final String? category;
  final Map<String, dynamic>? metadata;

  AlertData({
    required this.icon,
    required this.message,
    required this.severity,
    required this.action,
    DateTime? timestamp,
    this.category,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Obtiene el color asociado a la severidad
  Color getColor(ColorScheme colorScheme) {
    switch (severity) {
      case AlertSeverity.critical:
        return colorScheme.error;
      case AlertSeverity.warning:
        return Colors.orange;
      case AlertSeverity.info:
        return colorScheme.primary;
    }
  }

  /// Obtiene el texto de la severidad
  String get severityText {
    switch (severity) {
      case AlertSeverity.critical:
        return 'Crítico';
      case AlertSeverity.warning:
        return 'Advertencia';
      case AlertSeverity.info:
        return 'Información';
    }
  }

  /// Convierte a Map para serialización
  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'severity': severity.name,
      'action': action,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
      'metadata': metadata,
    };
  }

  /// Crea desde Map para deserialización
  factory AlertData.fromMap(Map<String, dynamic> map) {
    return AlertData(
      icon: Icons.info, // Default icon, se puede mapear según categoría
      message: map['message'] ?? '',
      severity: AlertSeverity.values.firstWhere(
        (e) => e.name == map['severity'],
        orElse: () => AlertSeverity.info,
      ),
      action: map['action'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      category: map['category'],
      metadata: map['metadata'],
    );
  }

  @override
  String toString() {
    return 'AlertData(message: $message, severity: $severity, action: $action, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AlertData &&
        other.message == message &&
        other.severity == severity &&
        other.action == action &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return message.hashCode ^
        severity.hashCode ^
        action.hashCode ^
        timestamp.hashCode;
  }
}

/// Extensión para obtener iconos según la categoría
extension AlertCategoryIcons on String {
  IconData get categoryIcon {
    switch (toLowerCase()) {
      case 'stock':
      case 'inventario':
        return Icons.inventory_2;
      case 'oee':
      case 'produccion':
        return Icons.precision_manufacturing;
      case 'downtime':
      case 'inactividad':
        return Icons.warning_amber;
      case 'quality':
      case 'calidad':
        return Icons.verified;
      case 'defects':
      case 'defectos':
        return Icons.error_outline;
      case 'resources':
      case 'recursos':
        return Icons.people;
      case 'energy':
      case 'energia':
        return Icons.bolt;
      case 'maintenance':
      case 'mantenimiento':
        return Icons.build;
      case 'safety':
      case 'seguridad':
        return Icons.security;
      default:
        return Icons.info;
    }
  }
}