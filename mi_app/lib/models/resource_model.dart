import 'package:flutter/foundation.dart';

enum ResourceType {
  equipment,
  personnel,
  material,
}

enum ResourceStatus {
  available,
  assigned,
  maintenance,
  unavailable,
}

class Resource {
  final String id;
  final String name;
  final String description;
  final ResourceType type;
  final ResourceStatus status;
  final double costPerHour;
  final double? totalCost;
  final String? location;
  final String? department;
  final Map<String, dynamic> specifications;
  final DateTime createdAt;
  final DateTime? lastUpdated;
  final String? assignedToProjectId;
  final String? assignedToTaskId;
  final DateTime? assignedFrom;
  final DateTime? assignedTo;

  const Resource({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.status,
    required this.costPerHour,
    this.totalCost,
    this.location,
    this.department,
    this.specifications = const {},
    required this.createdAt,
    this.lastUpdated,
    this.assignedToProjectId,
    this.assignedToTaskId,
    this.assignedFrom,
    this.assignedTo,
  });

  Resource copyWith({
    String? id,
    String? name,
    String? description,
    ResourceType? type,
    ResourceStatus? status,
    double? costPerHour,
    double? totalCost,
    String? location,
    String? department,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
    DateTime? lastUpdated,
    String? assignedToProjectId,
    String? assignedToTaskId,
    DateTime? assignedFrom,
    DateTime? assignedTo,
  }) {
    return Resource(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      costPerHour: costPerHour ?? this.costPerHour,
      totalCost: totalCost ?? this.totalCost,
      location: location ?? this.location,
      department: department ?? this.department,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      assignedToProjectId: assignedToProjectId ?? this.assignedToProjectId,
      assignedToTaskId: assignedToTaskId ?? this.assignedToTaskId,
      assignedFrom: assignedFrom ?? this.assignedFrom,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'status': status.name,
      'costPerHour': costPerHour,
      'totalCost': totalCost,
      'location': location,
      'department': department,
      'specifications': specifications,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
      'assignedToProjectId': assignedToProjectId,
      'assignedToTaskId': assignedToTaskId,
      'assignedFrom': assignedFrom?.toIso8601String(),
      'assignedTo': assignedTo?.toIso8601String(),
    };
  }

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      type: ResourceType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ResourceType.equipment,
      ),
      status: ResourceStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ResourceStatus.available,
      ),
      costPerHour: json['costPerHour']?.toDouble() ?? 0.0,
      totalCost: json['totalCost']?.toDouble(),
      location: json['location'],
      department: json['department'],
      specifications: Map<String, dynamic>.from(json['specifications'] ?? {}),
      createdAt: DateTime.parse(json['createdAt']),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
      assignedToProjectId: json['assignedToProjectId'],
      assignedToTaskId: json['assignedToTaskId'],
      assignedFrom: json['assignedFrom'] != null
          ? DateTime.parse(json['assignedFrom'])
          : null,
      assignedTo: json['assignedTo'] != null
          ? DateTime.parse(json['assignedTo'])
          : null,
    );
  }

  // Getters
  bool get isAvailable => status == ResourceStatus.available;
  bool get isAssigned => status == ResourceStatus.assigned;
  bool get isInMaintenance => status == ResourceStatus.maintenance;
  
  String get typeDisplayName {
    switch (type) {
      case ResourceType.equipment:
        return 'Equipo';
      case ResourceType.personnel:
        return 'Personal';
      case ResourceType.material:
        return 'Material';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case ResourceStatus.available:
        return 'Disponible';
      case ResourceStatus.assigned:
        return 'Asignado';
      case ResourceStatus.maintenance:
        return 'Mantenimiento';
      case ResourceStatus.unavailable:
        return 'No disponible';
    }
  }

  double calculateTotalCost(Duration duration) {
    final hours = duration.inMinutes / 60.0;
    return costPerHour * hours;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Resource && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Resource(id: $id, name: $name, type: $type, status: $status)';
  }
}

// Clase para asignación de recursos
class ResourceAssignment {
  final String id;
  final String resourceId;
  final String? projectId;
  final String? taskId;
  final DateTime assignedFrom;
  final DateTime assignedTo;
  final double allocatedPercentage; // 0.0 a 100.0
  final String? notes;
  final DateTime createdAt;
  final String assignedBy;

  const ResourceAssignment({
    required this.id,
    required this.resourceId,
    this.projectId,
    this.taskId,
    required this.assignedFrom,
    required this.assignedTo,
    required this.allocatedPercentage,
    this.notes,
    required this.createdAt,
    required this.assignedBy,
  });

  ResourceAssignment copyWith({
    String? id,
    String? resourceId,
    String? projectId,
    String? taskId,
    DateTime? assignedFrom,
    DateTime? assignedTo,
    double? allocatedPercentage,
    String? notes,
    DateTime? createdAt,
    String? assignedBy,
  }) {
    return ResourceAssignment(
      id: id ?? this.id,
      resourceId: resourceId ?? this.resourceId,
      projectId: projectId ?? this.projectId,
      taskId: taskId ?? this.taskId,
      assignedFrom: assignedFrom ?? this.assignedFrom,
      assignedTo: assignedTo ?? this.assignedTo,
      allocatedPercentage: allocatedPercentage ?? this.allocatedPercentage,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      assignedBy: assignedBy ?? this.assignedBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'resourceId': resourceId,
      'projectId': projectId,
      'taskId': taskId,
      'assignedFrom': assignedFrom.toIso8601String(),
      'assignedTo': assignedTo.toIso8601String(),
      'allocatedPercentage': allocatedPercentage,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'assignedBy': assignedBy,
    };
  }

  factory ResourceAssignment.fromJson(Map<String, dynamic> json) {
    return ResourceAssignment(
      id: json['id'],
      resourceId: json['resourceId'],
      projectId: json['projectId'],
      taskId: json['taskId'],
      assignedFrom: DateTime.parse(json['assignedFrom']),
      assignedTo: DateTime.parse(json['assignedTo']),
      allocatedPercentage: json['allocatedPercentage']?.toDouble() ?? 0.0,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      assignedBy: json['assignedBy'],
    );
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(assignedFrom) && now.isBefore(assignedTo);
  }

  Duration get duration => assignedTo.difference(assignedFrom);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResourceAssignment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ResourceAssignment(id: $id, resourceId: $resourceId, projectId: $projectId, taskId: $taskId)';
  }
}