import 'package:flutter/material.dart';

class ProductionEvent {
  final String id;
  final String title;
  final String? description;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String area;
  final ProductionEventStatus status;
  final String assignedTo;
  final List<String> resources;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final int priority; // 1 = Alta, 2 = Media, 3 = Baja

  ProductionEvent({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.area,
    required this.status,
    required this.assignedTo,
    this.resources = const [],
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.priority = 2,
  });

  String get timeRange => '$startTime - $endTime';

  Duration get duration {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    return end.difference(start);
  }

  DateTime _parseTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool get isPast {
    final now = DateTime.now();
    final eventEnd = _parseTime(endTime);
    return eventEnd.isBefore(now);
  }

  bool get isActive {
    final now = DateTime.now();
    final eventStart = _parseTime(startTime);
    final eventEnd = _parseTime(endTime);
    return now.isAfter(eventStart) && now.isBefore(eventEnd);
  }

  String get priorityText {
    switch (priority) {
      case 1:
        return 'Alta';
      case 2:
        return 'Media';
      case 3:
        return 'Baja';
      default:
        return 'Media';
    }
  }

  Color get priorityColor {
    switch (priority) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  ProductionEvent copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? area,
    ProductionEventStatus? status,
    String? assignedTo,
    List<String>? resources,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    int? priority,
  }) {
    return ProductionEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      area: area ?? this.area,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      resources: resources ?? this.resources,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'area': area,
      'status': status.name,
      'assignedTo': assignedTo,
      'resources': resources,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'notes': notes,
      'priority': priority,
    };
  }

  factory ProductionEvent.fromJson(Map<String, dynamic> json) {
    return ProductionEvent(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      startTime: json['startTime'],
      endTime: json['endTime'],
      area: json['area'],
      status: ProductionEventStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => ProductionEventStatus.scheduled,
      ),
      assignedTo: json['assignedTo'],
      resources: List<String>.from(json['resources'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      notes: json['notes'],
      priority: json['priority'] ?? 2,
    );
  }
}

enum ProductionEventStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
  delayed,
  onHold;

  String get displayName {
    switch (this) {
      case ProductionEventStatus.scheduled:
        return 'Programado';
      case ProductionEventStatus.inProgress:
        return 'En Progreso';
      case ProductionEventStatus.completed:
        return 'Completado';
      case ProductionEventStatus.cancelled:
        return 'Cancelado';
      case ProductionEventStatus.delayed:
        return 'Retrasado';
      case ProductionEventStatus.onHold:
        return 'En Espera';
    }
  }

  Color get color {
    switch (this) {
      case ProductionEventStatus.scheduled:
        return Colors.blue;
      case ProductionEventStatus.inProgress:
        return Colors.orange;
      case ProductionEventStatus.completed:
        return Colors.green;
      case ProductionEventStatus.cancelled:
        return Colors.red;
      case ProductionEventStatus.delayed:
        return Colors.red.shade300;
      case ProductionEventStatus.onHold:
        return Colors.grey;
    }
  }

  IconData get icon {
    switch (this) {
      case ProductionEventStatus.scheduled:
        return Icons.schedule;
      case ProductionEventStatus.inProgress:
        return Icons.play_circle;
      case ProductionEventStatus.completed:
        return Icons.check_circle;
      case ProductionEventStatus.cancelled:
        return Icons.cancel;
      case ProductionEventStatus.delayed:
        return Icons.access_time;
      case ProductionEventStatus.onHold:
        return Icons.pause_circle;
    }
  }
}

class ProductionShift {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final List<String> workDays; // ['monday', 'tuesday', etc.]
  final bool isActive;

  ProductionShift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.workDays,
    this.isActive = true,
  });

  String get timeRange => '$startTime - $endTime';

  bool isWorkDay(DateTime date) {
    const dayNames = [
      'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'
    ];
    final dayName = dayNames[date.weekday - 1];
    return workDays.contains(dayName);
  }

  Duration get duration {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    return end.difference(start);
  }

  DateTime _parseTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(2000, 1, 1, hour, minute); // Fecha dummy para cálculo
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startTime': startTime,
      'endTime': endTime,
      'workDays': workDays,
      'isActive': isActive,
    };
  }

  factory ProductionShift.fromJson(Map<String, dynamic> json) {
    return ProductionShift(
      id: json['id'],
      name: json['name'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      workDays: List<String>.from(json['workDays']),
      isActive: json['isActive'] ?? true,
    );
  }
}

class ProductionCalendarSettings {
  final bool showWeekends;
  final String defaultView; // 'month' or 'week'
  final List<ProductionShift> shifts;
  final Map<String, Color> areaColors;
  final bool enableNotifications;
  final int reminderMinutes;

  ProductionCalendarSettings({
    this.showWeekends = true,
    this.defaultView = 'month',
    this.shifts = const [],
    this.areaColors = const {},
    this.enableNotifications = true,
    this.reminderMinutes = 30,
  });

  ProductionCalendarSettings copyWith({
    bool? showWeekends,
    String? defaultView,
    List<ProductionShift>? shifts,
    Map<String, Color>? areaColors,
    bool? enableNotifications,
    int? reminderMinutes,
  }) {
    return ProductionCalendarSettings(
      showWeekends: showWeekends ?? this.showWeekends,
      defaultView: defaultView ?? this.defaultView,
      shifts: shifts ?? this.shifts,
      areaColors: areaColors ?? this.areaColors,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'showWeekends': showWeekends,
      'defaultView': defaultView,
      'shifts': shifts.map((shift) => shift.toJson()).toList(),
      'areaColors': areaColors.map((key, value) => MapEntry(key, value.value)),
      'enableNotifications': enableNotifications,
      'reminderMinutes': reminderMinutes,
    };
  }

  factory ProductionCalendarSettings.fromJson(Map<String, dynamic> json) {
    return ProductionCalendarSettings(
      showWeekends: json['showWeekends'] ?? true,
      defaultView: json['defaultView'] ?? 'month',
      shifts: (json['shifts'] as List<dynamic>? ?? [])
          .map((shiftJson) => ProductionShift.fromJson(shiftJson))
          .toList(),
      areaColors: (json['areaColors'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, Color(value))),
      enableNotifications: json['enableNotifications'] ?? true,
      reminderMinutes: json['reminderMinutes'] ?? 30,
    );
  }
}