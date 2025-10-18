import 'package:flutter/material.dart';
import '../models/project_model.dart';

class ProjectProvider with ChangeNotifier {
  List<Project> _projects = [];
  List<Task> _allTasks = [];
  Project? _selectedProject;
  String _searchQuery = '';
  ProjectStatus? _statusFilter;
  Priority? _priorityFilter;
  String? _assigneeFilter;
  bool _isLoading = false;

  // Getters
  List<Project> get projects => _projects;
  List<Task> get allTasks => _allTasks;
  Project? get selectedProject => _selectedProject;
  String get searchQuery => _searchQuery;
  ProjectStatus? get statusFilter => _statusFilter;
  Priority? get priorityFilter => _priorityFilter;
  String? get assigneeFilter => _assigneeFilter;
  bool get isLoading => _isLoading;

  // Filtered projects
  List<Project> get filteredProjects {
    var filtered = _projects.where((project) {
      bool matchesSearch = _searchQuery.isEmpty ||
          project.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          project.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      bool matchesStatus = _statusFilter == null || project.status == _statusFilter;
      
      return matchesSearch && matchesStatus;
    }).toList();

    // Sort by priority and due date
    filtered.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      
      // Handle null dates
      if (a.endDate == null && b.endDate == null) return 0;
      if (a.endDate == null) return 1;
      if (b.endDate == null) return -1;
      
      return a.endDate!.compareTo(b.endDate!);
    });

    return filtered;
  }

  // Tasks by status for Kanban board
  List<Task> getTasksByStatus(TaskStatus status) {
    return _allTasks.where((task) => task.status == status).toList();
  }

  // Tasks for selected project
  List<Task> get selectedProjectTasks {
    if (_selectedProject == null) return [];
    return _allTasks.where((task) => task.projectId == _selectedProject!.id).toList();
  }

  // Filtered tasks
  List<Task> getFilteredTasks({String? projectId}) {
    var tasks = projectId != null 
        ? _allTasks.where((task) => task.projectId == projectId).toList()
        : _allTasks;

    return tasks.where((task) {
      bool matchesSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase());
      
      bool matchesPriority = _priorityFilter == null || task.priority == _priorityFilter;
      bool matchesAssignee = _assigneeFilter == null || task.assigneeId == _assigneeFilter;
      
      return matchesSearch && matchesPriority && matchesAssignee;
    }).toList();
  }

  // Statistics
  Map<String, dynamic> get projectStatistics {
    int totalProjects = _projects.length;
    int activeProjects = _projects.where((p) => p.status == ProjectStatus.inProgress).length;
    int completedProjects = _projects.where((p) => p.status == ProjectStatus.completed).length;
    int overdueProjects = _projects.where((p) => p.isOverdue).length;
    
    double averageProgress = _projects.isEmpty 
        ? 0.0 
        : _projects.map((p) => p.progress).reduce((a, b) => a + b) / _projects.length;

    return {
      'totalProjects': totalProjects,
      'activeProjects': activeProjects,
      'completedProjects': completedProjects,
      'overdueProjects': overdueProjects,
      'averageProgress': averageProgress,
      'completionRate': totalProjects > 0 ? (completedProjects / totalProjects) * 100 : 0.0,
    };
  }

  Map<String, dynamic> get taskStatistics {
    int totalTasks = _allTasks.length;
    int pendingTasks = _allTasks.where((t) => t.status == TaskStatus.pending).length;
    int inProgressTasks = _allTasks.where((t) => t.status == TaskStatus.inProgress).length;
    int completedTasks = _allTasks.where((t) => t.status == TaskStatus.completed).length;
    int blockedTasks = _allTasks.where((t) => t.status == TaskStatus.blocked).length;
    int overdueTasks = _allTasks.where((t) => t.isOverdue).length;

    return {
      'totalTasks': totalTasks,
      'pendingTasks': pendingTasks,
      'inProgressTasks': inProgressTasks,
      'completedTasks': completedTasks,
      'blockedTasks': blockedTasks,
      'overdueTasks': overdueTasks,
      'completionRate': totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0.0,
    };
  }

  // Project CRUD operations
  void addProject(Project project) {
    _projects.add(project);
    notifyListeners();
  }

  void updateProject(Project updatedProject) {
    final index = _projects.indexWhere((p) => p.id == updatedProject.id);
    if (index != -1) {
      _projects[index] = updatedProject.copyWith(updatedAt: DateTime.now());
      if (_selectedProject?.id == updatedProject.id) {
        _selectedProject = _projects[index];
      }
      notifyListeners();
    }
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _allTasks.removeWhere((t) => t.projectId == projectId);
    if (_selectedProject?.id == projectId) {
      _selectedProject = null;
    }
    notifyListeners();
  }

  void selectProject(Project? project) {
    _selectedProject = project;
    notifyListeners();
  }

  // Task CRUD operations
  void addTask(Task task) {
    _allTasks.add(task);
    _updateProjectProgress(task.projectId);
    notifyListeners();
  }

  void updateTask(Task updatedTask) {
    final index = _allTasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _allTasks[index] = updatedTask.copyWith(updatedAt: DateTime.now());
      _updateProjectProgress(updatedTask.projectId);
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    final task = _allTasks.firstWhere((t) => t.id == taskId);
    _allTasks.removeWhere((t) => t.id == taskId);
    _updateProjectProgress(task.projectId);
    notifyListeners();
  }

  void moveTask(String taskId, TaskStatus newStatus) {
    final taskIndex = _allTasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final updatedTask = _allTasks[taskIndex].copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
        completedDate: newStatus == TaskStatus.completed ? DateTime.now() : null,
      );
      _allTasks[taskIndex] = updatedTask;
      _updateProjectProgress(updatedTask.projectId);
      notifyListeners();
    }
  }

  // Update project progress based on completed tasks
  void _updateProjectProgress(String projectId) {
    final projectTasks = _allTasks.where((t) => t.projectId == projectId).toList();
    if (projectTasks.isEmpty) return;

    final completedTasks = projectTasks.where((t) => t.status == TaskStatus.completed).length;
    final progress = completedTasks / projectTasks.length;

    final projectIndex = _projects.indexWhere((p) => p.id == projectId);
    if (projectIndex != -1) {
      _projects[projectIndex] = _projects[projectIndex].copyWith(
        progress: progress,
        updatedAt: DateTime.now(),
      );
    }
  }

  // Filters
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(ProjectStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setPriorityFilter(Priority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setAssigneeFilter(String? assigneeId) {
    _assigneeFilter = assigneeId;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _priorityFilter = null;
    _assigneeFilter = null;
    notifyListeners();
  }

  // Load projects (simulates API call)
  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();
    
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Load sample data for now
    loadSampleData();
    
    _isLoading = false;
    notifyListeners();
  }

  // Load sample data
  void loadSampleData() {
    final now = DateTime.now();
    
    // Sample projects
    final sampleProjects = [
      Project(
        id: 'proj_1',
        name: 'Modernización de Línea de Producción A',
        description: 'Actualización completa de la línea de producción principal con nueva maquinaria y sistemas de control.',
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 60)),
        status: ProjectStatus.inProgress,
        progress: 0.65,
        managerId: 'mgr_1',
        managerName: 'Carlos Rodríguez',
        teamMemberIds: ['emp_1', 'emp_2', 'emp_3'],
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now.subtract(const Duration(days: 1)),
        color: Colors.blue,
        category: 'Producción',
        budget: 150000.0,
        actualCost: 98000.0,
        tasks: [],
      ),
      Project(
        id: 'proj_2',
        name: 'Implementación Sistema de Calidad ISO 9001',
        description: 'Certificación ISO 9001 para mejorar los procesos de calidad y satisfacción del cliente.',
        startDate: now.subtract(const Duration(days: 15)),
        endDate: now.add(const Duration(days: 45)),
        status: ProjectStatus.inProgress,
        progress: 0.35,
        managerId: 'mgr_2',
        managerName: 'Ana Martínez',
        teamMemberIds: ['emp_4', 'emp_5'],
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 2)),
        color: Colors.green,
        category: 'Calidad',
        budget: 75000.0,
        actualCost: 25000.0,
        tasks: [],
      ),
      Project(
        id: 'proj_3',
        name: 'Optimización de Inventario',
        description: 'Implementación de sistema automatizado de gestión de inventario con códigos QR.',
        startDate: now.add(const Duration(days: 7)),
        endDate: now.add(const Duration(days: 90)),
        status: ProjectStatus.planning,
        progress: 0.0,
        managerId: 'mgr_3',
        managerName: 'Luis García',
        teamMemberIds: ['emp_6', 'emp_7'],
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 1)),
        color: Colors.orange,
        category: 'Logística',
        budget: 50000.0,
        actualCost: 0.0,
        tasks: [],
      ),
    ];

    // Sample tasks
    final sampleTasks = [
      // Tasks for Project 1
      Task(
        id: 'task_1',
        projectId: 'proj_1',
        title: 'Análisis de requerimientos técnicos',
        description: 'Evaluar las especificaciones técnicas de la nueva maquinaria.',
        status: TaskStatus.completed,
        priority: Priority.high,
        startDate: now.subtract(const Duration(days: 30)),
        dueDate: now.subtract(const Duration(days: 25)),
        completedDate: now.subtract(const Duration(days: 26)),
        assigneeId: 'emp_1',
        assigneeName: 'Pedro Sánchez',
        tags: ['análisis', 'técnico'],
        estimatedHours: 40.0,
        actualHours: 38.0,
        createdAt: now.subtract(const Duration(days: 32)),
        updatedAt: now.subtract(const Duration(days: 26)),
      ),
      Task(
        id: 'task_2',
        projectId: 'proj_1',
        title: 'Instalación de nueva maquinaria',
        description: 'Instalación física y configuración inicial de las máquinas.',
        status: TaskStatus.inProgress,
        priority: Priority.critical,
        startDate: now.subtract(const Duration(days: 10)),
        dueDate: now.add(const Duration(days: 15)),
        assigneeId: 'emp_2',
        assigneeName: 'María López',
        tags: ['instalación', 'maquinaria'],
        estimatedHours: 80.0,
        actualHours: 45.0,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Task(
        id: 'task_3',
        projectId: 'proj_1',
        title: 'Capacitación del personal',
        description: 'Entrenar al personal en el uso de la nueva maquinaria.',
        status: TaskStatus.pending,
        priority: Priority.medium,
        startDate: now.add(const Duration(days: 20)),
        dueDate: now.add(const Duration(days: 35)),
        assigneeId: 'emp_3',
        assigneeName: 'José Fernández',
        tags: ['capacitación', 'personal'],
        estimatedHours: 60.0,
        actualHours: 0.0,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      // Tasks for Project 2
      Task(
        id: 'task_4',
        projectId: 'proj_2',
        title: 'Documentación de procesos actuales',
        description: 'Mapear y documentar todos los procesos existentes.',
        status: TaskStatus.inProgress,
        priority: Priority.high,
        startDate: now.subtract(const Duration(days: 15)),
        dueDate: now.add(const Duration(days: 10)),
        assigneeId: 'emp_4',
        assigneeName: 'Carmen Ruiz',
        tags: ['documentación', 'procesos'],
        estimatedHours: 50.0,
        actualHours: 30.0,
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Task(
        id: 'task_5',
        projectId: 'proj_2',
        title: 'Auditoría interna de calidad',
        description: 'Realizar auditoría interna para identificar áreas de mejora.',
        status: TaskStatus.pending,
        priority: Priority.medium,
        startDate: now.add(const Duration(days: 15)),
        dueDate: now.add(const Duration(days: 30)),
        assigneeId: 'emp_5',
        assigneeName: 'Roberto Díaz',
        tags: ['auditoría', 'calidad'],
        estimatedHours: 35.0,
        actualHours: 0.0,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
    ];

    _projects = sampleProjects;
    _allTasks = sampleTasks;
    notifyListeners();
  }

  // Export data
  Map<String, dynamic> exportData() {
    return {
      'projects': _projects.map((p) => p.toJson()).toList(),
      'tasks': _allTasks.map((t) => t.toJson()).toList(),
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  // Import data
  void importData(Map<String, dynamic> data) {
    try {
      _projects = (data['projects'] as List<dynamic>)
          .map((json) => Project.fromJson(json))
          .toList();
      _allTasks = (data['tasks'] as List<dynamic>)
          .map((json) => Task.fromJson(json))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error importing data: $e');
    }
  }
}