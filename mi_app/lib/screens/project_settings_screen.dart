import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../widgets/custom_text_field.dart';

class ProjectSettingsScreen extends StatefulWidget {
  const ProjectSettingsScreen({super.key});

  @override
  State<ProjectSettingsScreen> createState() => _ProjectSettingsScreenState();
}

class _ProjectSettingsScreenState extends State<ProjectSettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Proyectos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Estados de Proyecto', icon: Icon(Icons.folder)),
            Tab(text: 'Estados de Tarea', icon: Icon(Icons.task)),
            Tab(text: 'Prioridades', icon: Icon(Icons.priority_high)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProjectStatusTab(),
          _buildTaskStatusTab(),
          _buildPriorityTab(),
        ],
      ),
    );
  }

  Widget _buildProjectStatusTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estados de Proyecto Disponibles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: ProjectStatus.values.length,
              itemBuilder: (context, index) {
                final status = ProjectStatus.values[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: status.color,
                      child: Icon(
                        _getProjectStatusIcon(status),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(status.displayName),
                    subtitle: Text(_getProjectStatusDescription(status)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editProjectStatus(status),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: status.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskStatusTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estados de Tarea Disponibles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: TaskStatus.values.length,
              itemBuilder: (context, index) {
                final status = TaskStatus.values[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: status.color,
                      child: Icon(
                        _getTaskStatusIcon(status),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(status.displayName),
                    subtitle: Text(_getTaskStatusDescription(status)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editTaskStatus(status),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: status.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Niveles de Prioridad Disponibles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: Priority.values.length,
              itemBuilder: (context, index) {
                final priority = Priority.values[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: priority.color,
                      child: Icon(
                        _getPriorityIcon(priority),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(priority.displayName),
                    subtitle: Text(_getPriorityDescription(priority)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editPriority(priority),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: priority.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getProjectStatusIcon(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planning:
        return Icons.design_services;
      case ProjectStatus.inProgress:
        return Icons.play_arrow;
      case ProjectStatus.onHold:
        return Icons.pause;
      case ProjectStatus.completed:
        return Icons.check_circle;
      case ProjectStatus.cancelled:
        return Icons.cancel;
    }
  }

  IconData _getTaskStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Icons.schedule;
      case TaskStatus.inProgress:
        return Icons.play_arrow;
      case TaskStatus.review:
        return Icons.rate_review;
      case TaskStatus.completed:
        return Icons.check_circle;
      case TaskStatus.blocked:
        return Icons.block;
    }
  }

  IconData _getPriorityIcon(Priority priority) {
    switch (priority) {
      case Priority.low:
        return Icons.keyboard_arrow_down;
      case Priority.medium:
        return Icons.remove;
      case Priority.high:
        return Icons.keyboard_arrow_up;
      case Priority.critical:
        return Icons.priority_high;
    }
  }

  String _getProjectStatusDescription(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planning:
        return 'Proyecto en fase de planificación y diseño';
      case ProjectStatus.inProgress:
        return 'Proyecto actualmente en desarrollo';
      case ProjectStatus.onHold:
        return 'Proyecto pausado temporalmente';
      case ProjectStatus.completed:
        return 'Proyecto finalizado exitosamente';
      case ProjectStatus.cancelled:
        return 'Proyecto cancelado o descontinuado';
    }
  }

  String _getTaskStatusDescription(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return 'Tarea pendiente de iniciar';
      case TaskStatus.inProgress:
        return 'Tarea en proceso de ejecución';
      case TaskStatus.review:
        return 'Tarea en revisión o validación';
      case TaskStatus.completed:
        return 'Tarea completada exitosamente';
      case TaskStatus.blocked:
        return 'Tarea bloqueada por dependencias';
    }
  }

  String _getPriorityDescription(Priority priority) {
    switch (priority) {
      case Priority.low:
        return 'Prioridad baja - No urgente';
      case Priority.medium:
        return 'Prioridad media - Importancia normal';
      case Priority.high:
        return 'Prioridad alta - Requiere atención';
      case Priority.critical:
        return 'Prioridad crítica - Urgente e importante';
    }
  }

  void _editProjectStatus(ProjectStatus status) {
    showDialog(
      context: context,
      builder: (context) => _StatusEditDialog(
        title: 'Editar Estado de Proyecto',
        currentName: status.displayName,
        currentColor: status.color,
        onSave: (name, color) {
          // En una implementación real, aquí se actualizaría el estado
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Funcionalidad de edición en desarrollo'),
            ),
          );
        },
      ),
    );
  }

  void _editTaskStatus(TaskStatus status) {
    showDialog(
      context: context,
      builder: (context) => _StatusEditDialog(
        title: 'Editar Estado de Tarea',
        currentName: status.displayName,
        currentColor: status.color,
        onSave: (name, color) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Funcionalidad de edición en desarrollo'),
            ),
          );
        },
      ),
    );
  }

  void _editPriority(Priority priority) {
    showDialog(
      context: context,
      builder: (context) => _StatusEditDialog(
        title: 'Editar Prioridad',
        currentName: priority.displayName,
        currentColor: priority.color,
        onSave: (name, color) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Funcionalidad de edición en desarrollo'),
            ),
          );
        },
      ),
    );
  }
}

class _StatusEditDialog extends StatefulWidget {
  final String title;
  final String currentName;
  final Color currentColor;
  final Function(String name, Color color) onSave;

  const _StatusEditDialog({
    required this.title,
    required this.currentName,
    required this.currentColor,
    required this.onSave,
  });

  @override
  State<_StatusEditDialog> createState() => _StatusEditDialogState();
}

class _StatusEditDialogState extends State<_StatusEditDialog> {
  late TextEditingController _nameController;
  late Color _selectedColor;

  final List<Color> _availableColors = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.teal,
    Colors.indigo,
    Colors.pink,
    Colors.amber,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _selectedColor = widget.currentColor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: _nameController,
            label: 'Nombre del Estado',
            hint: 'Ingrese el nombre del estado',
          ),
          const SizedBox(height: 16),
          const Text(
            'Color:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableColors.map((color) {
              final isSelected = color == _selectedColor;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                  });
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: Colors.black, width: 3)
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isNotEmpty) {
              widget.onSave(_nameController.text, _selectedColor);
              Navigator.pop(context);
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}