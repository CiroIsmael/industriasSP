import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';

import '../widgets/kanban_column.dart';
import 'create_task_screen.dart';

class KanbanBoardScreen extends StatefulWidget {
  const KanbanBoardScreen({super.key});

  @override
  State<KanbanBoardScreen> createState() => _KanbanBoardScreenState();
}

class _KanbanBoardScreenState extends State<KanbanBoardScreen> {
  final ScrollController _scrollController = ScrollController();
  Project? _selectedProject;
  bool _showAllTasks = true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, projectProvider, child) {
        return Scaffold(
          backgroundColor: Colors.grey[100],
          body: Column(
            children: [
              // Header with project selector and filters
              _buildHeader(projectProvider),
              
              // Kanban board
              Expanded(
                child: _buildKanbanBoard(projectProvider),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showCreateTaskDialog(projectProvider),
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ProjectProvider projectProvider) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Project selector
          Row(
            children: [
              Icon(
                Icons.view_kanban,
                color: Colors.blue[700],
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Tablero Kanban',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const Spacer(),
              // Show all tasks toggle
              Row(
                children: [
                  Text(
                    'Todas las tareas',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  Switch(
                    value: _showAllTasks,
                    onChanged: (value) {
                      setState(() {
                        _showAllTasks = value;
                        if (!value && _selectedProject == null && projectProvider.projects.isNotEmpty) {
                          _selectedProject = projectProvider.projects.first;
                        }
                      });
                    },
                    activeThumbColor: Colors.blue[700],
                  ),
                ],
              ),
            ],
          ),
          
          if (!_showAllTasks) ...[
            const SizedBox(height: 12),
            // Project dropdown
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Project?>(
                  value: _selectedProject,
                  hint: const Text('Seleccionar proyecto'),
                  isExpanded: true,
                  items: [
                    ...projectProvider.projects.map(
                      (project) => DropdownMenuItem<Project?>(
                        value: project,
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: project.color ?? Colors.blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                project.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  onChanged: (project) {
                    setState(() {
                      _selectedProject = project;
                    });
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKanbanBoard(ProjectProvider projectProvider) {
    final tasks = _showAllTasks 
        ? projectProvider.allTasks
        : (_selectedProject != null 
            ? projectProvider.getFilteredTasks(projectId: _selectedProject!.id)
            : <Task>[]);

    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: TaskStatus.values.map((status) {
          final statusTasks = tasks.where((task) => task.status == status).toList();
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: KanbanColumn(
              title: status.displayName,
              color: status.color,
              tasks: statusTasks,
              onTaskMoved: (taskId, newStatus) {
                projectProvider.moveTask(taskId, newStatus);
                _showTaskMovedSnackBar(taskId, newStatus, projectProvider);
              },
              onTaskTap: (task) => _showTaskDetail(task, projectProvider),
              onAddTask: () => _showCreateTaskDialog(projectProvider, status),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _showAllTasks ? 'No hay tareas' : 'No hay tareas en este proyecto',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _showAllTasks 
                ? 'Crea tu primera tarea para comenzar'
                : 'Selecciona un proyecto o crea una nueva tarea',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateTaskDialog(
              Provider.of<ProjectProvider>(context, listen: false),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Crear Tarea'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateTaskDialog(ProjectProvider projectProvider, [TaskStatus? initialStatus]) {
    if (projectProvider.projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Primero debes crear un proyecto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTaskScreen(
          initialProject: _selectedProject,
          initialStatus: initialStatus,
        ),
      ),
    );
  }

  void _showTaskDetail(Task task, ProjectProvider projectProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: _buildTaskDetailContent(task, projectProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDetailContent(Task task, ProjectProvider projectProvider) {
    final project = projectProvider.projects.firstWhere(
      (p) => p.id == task.projectId,
      orElse: () => Project(
        id: '',
        name: 'Proyecto no encontrado',
        description: '',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        status: ProjectStatus.planning,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateTaskScreen(
                      task: task,
                      initialProject: project,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Project info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (project.color ?? Colors.blue).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.folder,
                color: project.color ?? Colors.blue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                project.name,
                style: TextStyle(
                  color: project.color ?? Colors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Status and priority
        Row(
          children: [
            Expanded(
              child: _buildInfoChip(
                'Estado',
                task.status.displayName,
                task.status.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoChip(
                'Prioridad',
                task.priority.displayName,
                task.priority.color,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Description
        if (task.description.isNotEmpty) ...[
          const Text(
            'Descripción',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
        ],
        
        // Dates
        if (task.dueDate != null || task.startDate != null) ...[
          const Text(
            'Fechas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (task.startDate != null)
            _buildDateRow('Inicio', task.startDate!),
          if (task.dueDate != null)
            _buildDateRow('Vencimiento', task.dueDate!, isOverdue: task.isOverdue),
          if (task.completedDate != null)
            _buildDateRow('Completado', task.completedDate!),
          const SizedBox(height: 16),
        ],
        
        // Assignee
        if (task.assigneeName != null) ...[
          const Text(
            'Asignado a',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.blue[100],
                child: Text(
                  task.assigneeName![0].toUpperCase(),
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                task.assigneeName!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        
        // Hours
        if (task.estimatedHours > 0 || task.actualHours > 0) ...[
          const Text(
            'Horas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (task.estimatedHours > 0) ...[
                Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Estimadas: ${task.estimatedHours.toInt()}h',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
              if (task.estimatedHours > 0 && task.actualHours > 0)
                const SizedBox(width: 16),
              if (task.actualHours > 0) ...[
                Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Reales: ${task.actualHours.toInt()}h',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
        ],
        
        // Tags
        if (task.tags.isNotEmpty) ...[
          const Text(
            'Etiquetas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: task.tags.map((tag) => Chip(
              label: Text(
                tag,
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: Colors.grey[200],
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            )).toList(),
          ),
          const SizedBox(height: 16),
        ],
        
        // Notes
        if (task.notes != null && task.notes!.isNotEmpty) ...[
          const Text(
            'Notas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              task.notes!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime date, {bool isOverdue = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: isOverdue ? Colors.red : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '${date.day}/${date.month}/${date.year}',
            style: TextStyle(
              fontSize: 14,
              color: isOverdue ? Colors.red : Colors.grey[700],
              fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isOverdue) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.warning,
              size: 16,
              color: Colors.red,
            ),
          ],
        ],
      ),
    );
  }

  void _showTaskMovedSnackBar(String taskId, TaskStatus newStatus, ProjectProvider projectProvider) {
    final task = projectProvider.allTasks.firstWhere((t) => t.id == taskId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" movida a ${newStatus.displayName}'),
        backgroundColor: newStatus.color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}