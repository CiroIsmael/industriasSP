import 'package:flutter/material.dart';

enum ProjectStatus {
  planning('Planificación', Colors.blue),
  inProgress('En Progreso', Colors.orange),
  onHold('En Pausa', Colors.yellow),
  completed('Completado', Colors.green),
  cancelled('Cancelado', Colors.red);

  const ProjectStatus(this.displayName, this.color);
  final String displayName;
  final Color color;
}

enum TaskStatus {
  pending('Pendiente', Colors.grey),
  inProgress('En Proceso', Colors.blue),
  review('En Revisión', Colors.orange),
  completed('Completado', Colors.green),
  blocked('Bloqueado', Colors.red);

  const TaskStatus(this.displayName, this.color);
  final String displayName;
  final Color color;
}

enum Priority {
  low('Baja', Colors.green),
  medium('Media', Colors.orange),
  high('Alta', Colors.red),
  critical('Crítica', Colors.purple);

  const Priority(this.displayName, this.color);
  final String displayName;
  final Color color;
}

class Project {
  final String id;
  final String name;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final ProjectStatus status;
  final double progress; // 0.0 to 100.0
  final String? managerId;
  final String? managerName;
  final List<String> teamMemberIds;
  final List<Task> tasks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Color? color;
  final String? category;
  final double? budget;
  final double? actualCost;

  Project({
    required this.id,
    required this.name,
    required this.description,
    this.startDate,
    this.endDate,
    required this.status,
    this.progress = 0.0,
    this.managerId,
    this.managerName,
    this.teamMemberIds = const [],
    this.tasks = const [],
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.category,
    this.budget,
    this.actualCost,
  });

  Project copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    double? progress,
    String? managerId,
    String? managerName,
    List<String>? teamMemberIds,
    List<Task>? tasks,
    DateTime? createdAt,
    DateTime? updatedAt,
    Color? color,
    String? category,
    double? budget,
    double? actualCost,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      teamMemberIds: teamMemberIds ?? this.teamMemberIds,
      tasks: tasks ?? this.tasks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      color: color ?? this.color,
      category: category ?? this.category,
      budget: budget ?? this.budget,
      actualCost: actualCost ?? this.actualCost,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status.name,
      'progress': progress,
      'managerId': managerId,
      'managerName': managerName,
      'teamMemberIds': teamMemberIds,
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'color': color?.value,
      'category': category,
      'budget': budget,
      'actualCost': actualCost,
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      status: ProjectStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => ProjectStatus.planning,
      ),
      progress: json['progress']?.toDouble() ?? 0.0,
      managerId: json['managerId'],
      managerName: json['managerName'],
      teamMemberIds: List<String>.from(json['teamMemberIds'] ?? []),
      tasks: (json['tasks'] as List<dynamic>? ?? [])
          .map((taskJson) => Task.fromJson(taskJson))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      color: json['color'] != null ? Color(json['color']) : null,
      category: json['category'],
      budget: json['budget']?.toDouble(),
      actualCost: json['actualCost']?.toDouble(),
    );
  }

  bool get isOverdue => endDate != null && DateTime.now().isAfter(endDate!) && status != ProjectStatus.completed;
  bool get isActive => status == ProjectStatus.inProgress;
  int get daysRemaining => endDate?.difference(DateTime.now()).inDays ?? 0;
  double get completionPercentage => progress;
}

class Task {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final TaskStatus status;
  final Priority priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime? completedDate;
  final String? assigneeId;
  final String? assigneeName;
  final List<String> tags;
  final double estimatedHours;
  final double actualHours;
  final double progress; // 0.0 to 100.0
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> dependencies; // IDs of tasks that must be completed first
  final List<String> attachments;
  final String? notes;

  Task({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.startDate,
    this.dueDate,
    this.completedDate,
    this.assigneeId,
    this.assigneeName,
    this.tags = const [],
    this.estimatedHours = 0.0,
    this.actualHours = 0.0,
    this.progress = 0.0,
    required this.createdAt,
    required this.updatedAt,
    this.dependencies = const [],
    this.attachments = const [],
    this.notes,
  });

  Task copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    TaskStatus? status,
    Priority? priority,
    DateTime? startDate,
    DateTime? dueDate,
    DateTime? completedDate,
    String? assigneeId,
    String? assigneeName,
    List<String>? tags,
    double? estimatedHours,
    double? actualHours,
    double? progress,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? dependencies,
    List<String>? attachments,
    String? notes,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      completedDate: completedDate ?? this.completedDate,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      tags: tags ?? this.tags,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dependencies: dependencies ?? this.dependencies,
      attachments: attachments ?? this.attachments,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'status': status.name,
      'priority': priority.name,
      'startDate': startDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'assigneeId': assigneeId,
      'assigneeName': assigneeName,
      'tags': tags,
      'estimatedHours': estimatedHours,
      'actualHours': actualHours,
      'progress': progress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'dependencies': dependencies,
      'attachments': attachments,
      'notes': notes,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      projectId: json['projectId'],
      title: json['title'],
      description: json['description'],
      status: TaskStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      priority: Priority.values.firstWhere(
        (priority) => priority.name == json['priority'],
        orElse: () => Priority.medium,
      ),
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      completedDate: json['completedDate'] != null ? DateTime.parse(json['completedDate']) : null,
      assigneeId: json['assigneeId'],
      assigneeName: json['assigneeName'],
      tags: List<String>.from(json['tags'] ?? []),
      estimatedHours: json['estimatedHours']?.toDouble() ?? 0.0,
      actualHours: json['actualHours']?.toDouble() ?? 0.0,
      progress: json['progress']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      dependencies: List<String>.from(json['dependencies'] ?? []),
      attachments: List<String>.from(json['attachments'] ?? []),
      notes: json['notes'],
    );
  }

  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!) && status != TaskStatus.completed;
  bool get isCompleted => status == TaskStatus.completed;
  bool get isBlocked => status == TaskStatus.blocked;
  int get daysUntilDue => dueDate?.difference(DateTime.now()).inDays ?? 0;
}