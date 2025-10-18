import 'package:flutter/foundation.dart';
import '../models/resource_model.dart';

class ResourceProvider with ChangeNotifier {
  List<Resource> _resources = [];
  List<ResourceAssignment> _assignments = [];
  bool _isLoading = false;
  String _searchQuery = '';
  ResourceType? _filterType;
  ResourceStatus? _filterStatus;
  String? _filterDepartment;

  // Getters
  List<Resource> get resources => _resources;
  List<ResourceAssignment> get assignments => _assignments;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  ResourceType? get filterType => _filterType;
  ResourceStatus? get filterStatus => _filterStatus;
  String? get filterDepartment => _filterDepartment;

  // Filtered resources
  List<Resource> get filteredResources {
    var filtered = _resources.where((resource) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!resource.name.toLowerCase().contains(query) &&
            !resource.description.toLowerCase().contains(query) &&
            !(resource.department?.toLowerCase().contains(query) ?? false)) {
          return false;
        }
      }

      // Type filter
      if (_filterType != null && resource.type != _filterType) {
        return false;
      }

      // Status filter
      if (_filterStatus != null && resource.status != _filterStatus) {
        return false;
      }

      // Department filter
      if (_filterDepartment != null && resource.department != _filterDepartment) {
        return false;
      }

      return true;
    }).toList();

    // Sort by name
    filtered.sort((a, b) => a.name.compareTo(b.name));
    return filtered;
  }

  // Available resources (not assigned)
  List<Resource> get availableResources {
    return _resources.where((resource) => resource.isAvailable).toList();
  }

  // Assigned resources
  List<Resource> get assignedResources {
    return _resources.where((resource) => resource.isAssigned).toList();
  }

  // Resources by type
  List<Resource> getResourcesByType(ResourceType type) {
    return _resources.where((resource) => resource.type == type).toList();
  }

  // Active assignments
  List<ResourceAssignment> get activeAssignments {
    return _assignments.where((assignment) => assignment.isActive).toList();
  }

  // Assignments for a specific project
  List<ResourceAssignment> getAssignmentsForProject(String projectId) {
    return _assignments
        .where((assignment) => assignment.projectId == projectId)
        .toList();
  }

  // Assignments for a specific task
  List<ResourceAssignment> getAssignmentsForTask(String taskId) {
    return _assignments
        .where((assignment) => assignment.taskId == taskId)
        .toList();
  }

  // Get resource by ID
  Resource? getResourceById(String id) {
    try {
      return _resources.firstWhere((resource) => resource.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get assignment by ID
  ResourceAssignment? getAssignmentById(String id) {
    try {
      return _assignments.firstWhere((assignment) => assignment.id == id);
    } catch (e) {
      return null;
    }
  }

  // Statistics
  Map<ResourceType, int> get resourceCountByType {
    final counts = <ResourceType, int>{};
    for (final type in ResourceType.values) {
      counts[type] = _resources.where((r) => r.type == type).length;
    }
    return counts;
  }

  Map<ResourceStatus, int> get resourceCountByStatus {
    final counts = <ResourceStatus, int>{};
    for (final status in ResourceStatus.values) {
      counts[status] = _resources.where((r) => r.status == status).length;
    }
    return counts;
  }

  double get totalResourceCost {
    return _resources.fold(0.0, (sum, resource) => sum + resource.costPerHour);
  }

  double get averageResourceCost {
    if (_resources.isEmpty) return 0.0;
    return totalResourceCost / _resources.length;
  }

  // CRUD Operations for Resources
  Future<void> loadResources() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Load sample data if empty
      if (_resources.isEmpty) {
        _loadSampleResources();
      }
    } catch (e) {
      debugPrint('Error loading resources: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addResource(Resource resource) async {
    _resources.add(resource);
    notifyListeners();
  }

  Future<void> updateResource(Resource updatedResource) async {
    final index = _resources.indexWhere((r) => r.id == updatedResource.id);
    if (index != -1) {
      _resources[index] = updatedResource;
      notifyListeners();
    }
  }

  Future<void> deleteResource(String resourceId) async {
    _resources.removeWhere((r) => r.id == resourceId);
    // Also remove related assignments
    _assignments.removeWhere((a) => a.resourceId == resourceId);
    notifyListeners();
  }

  // CRUD Operations for Assignments
  Future<void> assignResource({
    required String resourceId,
    String? projectId,
    String? taskId,
    required DateTime assignedFrom,
    required DateTime assignedTo,
    required double allocatedPercentage,
    String? notes,
    required String assignedBy,
  }) async {
    final assignment = ResourceAssignment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      resourceId: resourceId,
      projectId: projectId,
      taskId: taskId,
      assignedFrom: assignedFrom,
      assignedTo: assignedTo,
      allocatedPercentage: allocatedPercentage,
      notes: notes,
      createdAt: DateTime.now(),
      assignedBy: assignedBy,
    );

    _assignments.add(assignment);

    // Update resource status
    final resourceIndex = _resources.indexWhere((r) => r.id == resourceId);
    if (resourceIndex != -1) {
      _resources[resourceIndex] = _resources[resourceIndex].copyWith(
        status: ResourceStatus.assigned,
        assignedToProjectId: projectId,
        assignedToTaskId: taskId,
        assignedFrom: assignedFrom,
        assignedTo: assignedTo,
        lastUpdated: DateTime.now(),
      );
    }

    notifyListeners();
  }

  Future<void> unassignResource(String assignmentId) async {
    final assignment = getAssignmentById(assignmentId);
    if (assignment != null) {
      _assignments.removeWhere((a) => a.id == assignmentId);

      // Update resource status to available
      final resourceIndex = _resources.indexWhere((r) => r.id == assignment.resourceId);
      if (resourceIndex != -1) {
        _resources[resourceIndex] = _resources[resourceIndex].copyWith(
          status: ResourceStatus.available,
          assignedToProjectId: null,
          assignedToTaskId: null,
          assignedFrom: null,
          assignedTo: null,
          lastUpdated: DateTime.now(),
        );
      }

      notifyListeners();
    }
  }

  Future<void> updateAssignment(ResourceAssignment updatedAssignment) async {
    final index = _assignments.indexWhere((a) => a.id == updatedAssignment.id);
    if (index != -1) {
      _assignments[index] = updatedAssignment;
      notifyListeners();
    }
  }

  // Filter methods
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setTypeFilter(ResourceType? type) {
    _filterType = type;
    notifyListeners();
  }

  void setStatusFilter(ResourceStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setDepartmentFilter(String? department) {
    _filterDepartment = department;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterType = null;
    _filterStatus = null;
    _filterDepartment = null;
    notifyListeners();
  }

  // Get unique departments
  List<String> get departments {
    final departments = _resources
        .where((r) => r.department != null)
        .map((r) => r.department!)
        .toSet()
        .toList();
    departments.sort();
    return departments;
  }

  // Calculate resource utilization
  double getResourceUtilization(String resourceId) {
    final activeAssignments = _assignments
        .where((a) => a.resourceId == resourceId && a.isActive)
        .toList();
    
    if (activeAssignments.isEmpty) return 0.0;
    
    return activeAssignments
        .fold(0.0, (sum, assignment) => sum + assignment.allocatedPercentage);
  }

  // Check if resource is available for a time period
  bool isResourceAvailable(String resourceId, DateTime from, DateTime to) {
    final resource = getResourceById(resourceId);
    if (resource == null || !resource.isAvailable) return false;

    final conflictingAssignments = _assignments.where((assignment) {
      if (assignment.resourceId != resourceId) return false;
      
      // Check for time overlap
      return (from.isBefore(assignment.assignedTo) && to.isAfter(assignment.assignedFrom));
    }).toList();

    return conflictingAssignments.isEmpty;
  }

  // Load sample data
  void _loadSampleResources() {
    final now = DateTime.now();
    
    _resources = [
      Resource(
        id: '1',
        name: 'Horno Industrial A1',
        description: 'Horno de alta capacidad para producción',
        type: ResourceType.equipment,
        status: ResourceStatus.available,
        costPerHour: 150.0,
        location: 'Planta Principal - Área A',
        department: 'Producción',
        specifications: {
          'capacidad': '500 kg/h',
          'temperatura_max': '800°C',
          'energia': 'Gas natural',
        },
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      Resource(
        id: '2',
        name: 'Juan Pérez',
        description: 'Operador de maquinaria especializado',
        type: ResourceType.personnel,
        status: ResourceStatus.assigned,
        costPerHour: 25.0,
        department: 'Producción',
        specifications: {
          'experiencia': '5 años',
          'certificaciones': 'Operador Industrial Nivel 2',
          'turno': 'Mañana',
        },
        createdAt: now.subtract(const Duration(days: 60)),
        assignedToProjectId: '1',
      ),
      Resource(
        id: '3',
        name: 'Acero Inoxidable 304',
        description: 'Material para estructuras y componentes',
        type: ResourceType.material,
        status: ResourceStatus.available,
        costPerHour: 0.0,
        totalCost: 1200.0,
        location: 'Almacén B - Estante 15',
        department: 'Materiales',
        specifications: {
          'cantidad': '500 kg',
          'grosor': '2mm',
          'calidad': 'AISI 304',
        },
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      Resource(
        id: '4',
        name: 'Mezcladora Industrial B2',
        description: 'Equipo de mezclado para ingredientes',
        type: ResourceType.equipment,
        status: ResourceStatus.maintenance,
        costPerHour: 80.0,
        location: 'Planta Principal - Área B',
        department: 'Producción',
        specifications: {
          'capacidad': '200 L',
          'velocidad': '0-100 RPM',
          'material': 'Acero inoxidable',
        },
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      Resource(
        id: '5',
        name: 'María González',
        description: 'Supervisora de calidad',
        type: ResourceType.personnel,
        status: ResourceStatus.available,
        costPerHour: 35.0,
        department: 'Calidad',
        specifications: {
          'experiencia': '8 años',
          'certificaciones': 'ISO 9001 Lead Auditor',
          'turno': 'Completo',
        },
        createdAt: now.subtract(const Duration(days: 90)),
      ),
    ];

    // Sample assignments
    _assignments = [
      ResourceAssignment(
        id: '1',
        resourceId: '2',
        projectId: '1',
        assignedFrom: now.subtract(const Duration(days: 5)),
        assignedTo: now.add(const Duration(days: 10)),
        allocatedPercentage: 100.0,
        notes: 'Asignado como operador principal',
        createdAt: now.subtract(const Duration(days: 5)),
        assignedBy: 'admin',
      ),
    ];
  }

  // Export/Import functionality
  Map<String, dynamic> exportData() {
    return {
      'resources': _resources.map((r) => r.toJson()).toList(),
      'assignments': _assignments.map((a) => a.toJson()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  void importData(Map<String, dynamic> data) {
    try {
      _resources = (data['resources'] as List)
          .map((json) => Resource.fromJson(json))
          .toList();
      
      _assignments = (data['assignments'] as List)
          .map((json) => ResourceAssignment.fromJson(json))
          .toList();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error importing resource data: $e');
    }
  }
}