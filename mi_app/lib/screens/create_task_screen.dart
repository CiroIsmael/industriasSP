import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';
import '../styles/app_styles.dart';

class CreateTaskScreen extends StatefulWidget {
  final Task? task;
  final Project? initialProject;
  final TaskStatus? initialStatus;

  const CreateTaskScreen({
    super.key,
    this.task,
    this.initialProject,
    this.initialStatus,
  });

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _assigneeController = TextEditingController();
  final _estimatedHoursController = TextEditingController();
  final _actualHoursController = TextEditingController();
  final _tagsController = TextEditingController();
  
  Project? _selectedProject;
  TaskStatus _selectedStatus = TaskStatus.pending;
  Priority _selectedPriority = Priority.medium;
  DateTime? _startDate;
  DateTime? _dueDate;
  double _progress = 0.0;
  List<String> _tags = [];
  
  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (_isEditing) {
      final task = widget.task!;
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _notesController.text = task.notes ?? '';
      _assigneeController.text = task.assigneeName ?? '';
      _estimatedHoursController.text = task.estimatedHours > 0 ? task.estimatedHours.toString() : '';
      _actualHoursController.text = task.actualHours > 0 ? task.actualHours.toString() : '';
      _selectedStatus = task.status;
      _selectedPriority = task.priority;
      _startDate = task.startDate;
      _dueDate = task.dueDate;
      _progress = task.progress;
      _tags = List.from(task.tags);
      _tagsController.text = _tags.join(', ');
    } else {
      _selectedProject = widget.initialProject;
      _selectedStatus = widget.initialStatus ?? TaskStatus.pending;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _assigneeController.dispose();
    _estimatedHoursController.dispose();
    _actualHoursController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, projectProvider, child) {
        if (_isEditing && _selectedProject == null) {
          _selectedProject = projectProvider.projects.firstWhere(
            (p) => p.id == widget.task!.projectId,
            orElse: () => projectProvider.projects.isNotEmpty 
                ? projectProvider.projects.first 
                : Project(
                    id: '',
                    name: 'Sin proyecto',
                    description: '',
                    startDate: DateTime.now(),
                    endDate: DateTime.now(),
                    status: ProjectStatus.planning,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
          );
        }

        return Scaffold(
          backgroundColor: AppStyles.lightColor,
          appBar: AppBar(
            title: Text(
              _isEditing ? 'Editar Tarea' : 'Nueva Tarea',
              style: AppStyles.headingStyle.copyWith(
                color: AppStyles.deepBlue,
                fontSize: 20,
              ),
            ),
            backgroundColor: AppStyles.paleBlue,
        foregroundColor: AppStyles.deepBlue,
            elevation: 0,
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: AppStyles.softGradient,
              ),
            ),
            actions: [
              if (_isEditing)
                IconButton(
                  onPressed: () => _showDeleteConfirmation(projectProvider),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBasicInfoSection(projectProvider),
                  const SizedBox(height: 24),
                  _buildProjectAndStatusSection(projectProvider),
                  const SizedBox(height: 24),
                  _buildDatesSection(),
                  const SizedBox(height: 24),
                  _buildAssignmentSection(),
                  const SizedBox(height: 24),
                  _buildProgressSection(),
                  const SizedBox(height: 24),
                  _buildTagsSection(),
                  const SizedBox(height: 24),
                  _buildNotesSection(),
                  const SizedBox(height: 32),
                  _buildActionButtons(projectProvider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBasicInfoSection(ProjectProvider projectProvider) {
    return _buildSection(
      title: 'Información Básica',
      icon: Icons.info_outline,
      children: [
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Título de la tarea *',
            hintText: 'Ingresa el título de la tarea',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.title),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'El título es obligatorio';
            }
            return null;
          },
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Descripción',
            hintText: 'Describe la tarea en detalle',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _buildProjectAndStatusSection(ProjectProvider projectProvider) {
    return _buildSection(
      title: 'Proyecto y Estado',
      icon: Icons.folder_outlined,
      children: [
        // Project selector
        DropdownButtonFormField<Project?>(
          value: _selectedProject,
          decoration: const InputDecoration(
            labelText: 'Proyecto *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.folder),
          ),
          validator: (value) {
            if (value == null) {
              return 'Selecciona un proyecto';
            }
            return null;
          },
          items: projectProvider.projects.map((project) {
            return DropdownMenuItem<Project?>(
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
            );
          }).toList(),
          onChanged: (project) {
            setState(() {
              _selectedProject = project;
            });
          },
        ),
        const SizedBox(height: 16),
        
        // Status and Priority
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<TaskStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                items: TaskStatus.values.map((status) {
                  return DropdownMenuItem<TaskStatus>(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: status.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(status.displayName),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (status) {
                  setState(() {
                    _selectedStatus = status!;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<Priority>(
                value: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.priority_high),
                ),
                items: Priority.values.map((priority) {
                  return DropdownMenuItem<Priority>(
                    value: priority,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: priority.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(priority.displayName),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (priority) {
                  setState(() {
                    _selectedPriority = priority!;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDatesSection() {
    return _buildSection(
      title: 'Fechas',
      icon: Icons.calendar_today,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de inicio',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.play_arrow),
                  ),
                  child: Text(
                    _startDate != null
                        ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _startDate != null ? Colors.black : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de vencimiento',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag),
                  ),
                  child: Text(
                    _dueDate != null
                        ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _dueDate != null ? Colors.black : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_startDate != null || _dueDate != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              if (_startDate != null)
                TextButton.icon(
                  onPressed: () => setState(() => _startDate = null),
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Limpiar inicio'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
                ),
              if (_dueDate != null)
                TextButton.icon(
                  onPressed: () => setState(() => _dueDate = null),
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Limpiar vencimiento'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildAssignmentSection() {
    return _buildSection(
      title: 'Asignación y Tiempo',
      icon: Icons.person_outline,
      children: [
        TextFormField(
          controller: _assigneeController,
          decoration: const InputDecoration(
            labelText: 'Asignado a',
            hintText: 'Nombre de la persona responsable',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _estimatedHoursController,
                decoration: const InputDecoration(
                  labelText: 'Horas estimadas',
                  hintText: '0',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.schedule),
                  suffixText: 'h',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final hours = double.tryParse(value);
                    if (hours == null || hours < 0) {
                      return 'Ingresa un número válido';
                    }
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _actualHoursController,
                decoration: const InputDecoration(
                  labelText: 'Horas reales',
                  hintText: '0',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer),
                  suffixText: 'h',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final hours = double.tryParse(value);
                    if (hours == null || hours < 0) {
                      return 'Ingresa un número válido';
                    }
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return _buildSection(
      title: 'Progreso',
      icon: Icons.trending_up,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Progreso: ${_progress.toInt()}%',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _selectedStatus.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_progress.toInt()}%',
                    style: TextStyle(
                      color: _selectedStatus.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _selectedStatus.color,
                thumbColor: _selectedStatus.color,
                overlayColor: _selectedStatus.color.withValues(alpha: 0.2),
                inactiveTrackColor: Colors.grey[300],
              ),
              child: Slider(
                value: _progress,
                min: 0,
                max: 100,
                divisions: 20,
                onChanged: (value) {
                  setState(() {
                    _progress = value;
                  });
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '0%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '50%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '100%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return _buildSection(
      title: 'Etiquetas',
      icon: Icons.label_outline,
      children: [
        TextFormField(
          controller: _tagsController,
          decoration: const InputDecoration(
            labelText: 'Etiquetas',
            hintText: 'frontend, urgente, bug (separadas por comas)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.label),
          ),
          onChanged: (value) {
            setState(() {
              _tags = value
                  .split(',')
                  .map((tag) => tag.trim())
                  .where((tag) => tag.isNotEmpty)
                  .toList();
            });
          },
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: _tags.map((tag) => Chip(
              label: Text(
                tag,
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: Colors.blue[50],
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() {
                  _tags.remove(tag);
                  _tagsController.text = _tags.join(', ');
                });
              },
            )).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildNotesSection() {
    return _buildSection(
      title: 'Notas Adicionales',
      icon: Icons.note_outlined,
      children: [
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notas',
            hintText: 'Información adicional, comentarios, etc.',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.note),
          ),
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppStyles.lightColor,
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppStyles.primaryBlue.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppStyles.mediumBlue.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppStyles.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppStyles.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: AppStyles.subheadingStyle.copyWith(
                  color: AppStyles.deepBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActionButtons(ProjectProvider projectProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppStyles.primaryBlue.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: AppStyles.mediumBlue, width: 2),
              foregroundColor: AppStyles.mediumBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Cancelar',
                style: AppStyles.buttonTextStyle.copyWith(
                  color: AppStyles.mediumBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: AppStyles.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppStyles.primaryBlue.withValues(alpha: 0.3),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _saveTask(projectProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Actualizar' : 'Crear Tarea',
                  style: AppStyles.buttonTextStyle.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate 
          ? (_startDate ?? DateTime.now())
          : (_dueDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // If start date is after due date, clear due date
          if (_dueDate != null && picked.isAfter(_dueDate!)) {
            _dueDate = null;
          }
        } else {
          _dueDate = picked;
          // If due date is before start date, clear start date
          if (_startDate != null && picked.isBefore(_startDate!)) {
            _startDate = null;
          }
        }
      });
    }
  }

  void _saveTask(ProjectProvider projectProvider) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedProject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona un proyecto'),
          backgroundColor: AppStyles.deepBlue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final task = Task(
      id: _isEditing ? widget.task!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      projectId: _selectedProject!.id,
      status: _selectedStatus,
      priority: _selectedPriority,
      startDate: _startDate,
      dueDate: _dueDate,
      assigneeName: _assigneeController.text.trim().isNotEmpty 
          ? _assigneeController.text.trim() 
          : null,
      estimatedHours: double.tryParse(_estimatedHoursController.text) ?? 0.0,
      actualHours: double.tryParse(_actualHoursController.text) ?? 0.0,
      progress: _progress,
      tags: _tags,
      notes: _notesController.text.trim().isNotEmpty 
          ? _notesController.text.trim() 
          : null,
      createdAt: _isEditing ? widget.task!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
      completedDate: _selectedStatus == TaskStatus.completed 
          ? DateTime.now() 
          : null,
    );

    if (_isEditing) {
      projectProvider.updateTask(task);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tarea actualizada exitosamente'),
          backgroundColor: AppStyles.primaryBlue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      projectProvider.addTask(task);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Tarea creada exitosamente'),
          backgroundColor: AppStyles.primaryBlue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }

    Navigator.pop(context);
  }

  void _showDeleteConfirmation(ProjectProvider projectProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: AppStyles.lightColor,
        title: Text(
          'Eliminar Tarea',
          style: AppStyles.subheadingStyle.copyWith(
            color: AppStyles.deepBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${widget.task!.title}"?',
          style: AppStyles.bodyStyle.copyWith(
            color: AppStyles.deepBlue,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppStyles.mediumBlue,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              'Cancelar',
              style: AppStyles.buttonTextStyle.copyWith(
                color: AppStyles.mediumBlue,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              onPressed: () {
                projectProvider.deleteTask(widget.task!.id);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close screen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Tarea eliminada'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'Eliminar',
                style: AppStyles.buttonTextStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}