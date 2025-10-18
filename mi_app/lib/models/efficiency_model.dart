import 'package:flutter/material.dart';

class EfficiencyIndicator {
  final String id;
  final String name;
  final String type; // 'area' or 'machine'
  final double currentValue;
  final double targetValue;
  final String unit;
  final DateTime lastUpdated;
  final List<EfficiencyDataPoint> history;
  final AlertLevel alertLevel;
  final String? description;

  EfficiencyIndicator({
    required this.id,
    required this.name,
    required this.type,
    required this.currentValue,
    required this.targetValue,
    required this.unit,
    required this.lastUpdated,
    required this.history,
    required this.alertLevel,
    this.description,
  });

  double get efficiency => (currentValue / targetValue) * 100;
  
  bool get isAboveTarget => currentValue >= targetValue;
  
  String get efficiencyPercentage => '${efficiency.toStringAsFixed(1)}%';

  factory EfficiencyIndicator.fromJson(Map<String, dynamic> json) {
    return EfficiencyIndicator(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      currentValue: json['currentValue'].toDouble(),
      targetValue: json['targetValue'].toDouble(),
      unit: json['unit'],
      lastUpdated: DateTime.parse(json['lastUpdated']),
      history: (json['history'] as List)
          .map((item) => EfficiencyDataPoint.fromJson(item))
          .toList(),
      alertLevel: AlertLevel.values.firstWhere(
        (level) => level.name == json['alertLevel'],
        orElse: () => AlertLevel.normal,
      ),
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'currentValue': currentValue,
      'targetValue': targetValue,
      'unit': unit,
      'lastUpdated': lastUpdated.toIso8601String(),
      'history': history.map((item) => item.toJson()).toList(),
      'alertLevel': alertLevel.name,
      'description': description,
    };
  }
}

class EfficiencyDataPoint {
  final DateTime timestamp;
  final double value;
  final String? note;

  EfficiencyDataPoint({
    required this.timestamp,
    required this.value,
    this.note,
  });

  factory EfficiencyDataPoint.fromJson(Map<String, dynamic> json) {
    return EfficiencyDataPoint(
      timestamp: DateTime.parse(json['timestamp']),
      value: json['value'].toDouble(),
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'value': value,
      'note': note,
    };
  }
}

enum AlertLevel {
  critical,
  warning,
  normal,
  good;

  String get displayName {
    switch (this) {
      case AlertLevel.critical:
        return 'Crítico';
      case AlertLevel.warning:
        return 'Advertencia';
      case AlertLevel.normal:
        return 'Normal';
      case AlertLevel.good:
        return 'Excelente';
    }
  }

  Color get color {
    switch (this) {
      case AlertLevel.critical:
        return Colors.red;
      case AlertLevel.warning:
        return Colors.orange;
      case AlertLevel.normal:
        return Colors.blue;
      case AlertLevel.good:
        return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case AlertLevel.critical:
        return Icons.error;
      case AlertLevel.warning:
        return Icons.warning;
      case AlertLevel.normal:
        return Icons.info;
      case AlertLevel.good:
        return Icons.check_circle;
    }
  }
}

class EfficiencyAlert {
  final String id;
  final String indicatorId;
  final String indicatorName;
  final AlertLevel level;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String? actionRequired;

  EfficiencyAlert({
    required this.id,
    required this.indicatorId,
    required this.indicatorName,
    required this.level,
    required this.message,
    required this.timestamp,
    required this.isRead,
    this.actionRequired,
  });

  factory EfficiencyAlert.fromJson(Map<String, dynamic> json) {
    return EfficiencyAlert(
      id: json['id'],
      indicatorId: json['indicatorId'],
      indicatorName: json['indicatorName'],
      level: AlertLevel.values.firstWhere(
        (level) => level.name == json['level'],
        orElse: () => AlertLevel.normal,
      ),
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['isRead'],
      actionRequired: json['actionRequired'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'indicatorId': indicatorId,
      'indicatorName': indicatorName,
      'level': level.name,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'actionRequired': actionRequired,
    };
  }

  EfficiencyAlert copyWith({
    String? id,
    String? indicatorId,
    String? indicatorName,
    AlertLevel? level,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    String? actionRequired,
  }) {
    return EfficiencyAlert(
      id: id ?? this.id,
      indicatorId: indicatorId ?? this.indicatorId,
      indicatorName: indicatorName ?? this.indicatorName,
      level: level ?? this.level,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      actionRequired: actionRequired ?? this.actionRequired,
    );
  }
}