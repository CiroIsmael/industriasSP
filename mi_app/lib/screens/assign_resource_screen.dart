import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/resource_model.dart';
import '../models/project_model.dart';
import '../providers/resource_provider.dart';
import '../providers/project_provider.dart';
import '../widgets/custom_text_field.dart';

class AssignResourceScreen extends StatefulWidget {
  final Resource resource;

  const AssignResourceScreen({super.key, required this.resource});

  @override
  State<AssignResourceScreen> createState() => _AssignResourceScreenState();
}

class _AssignResourceScreenState extends State<AssignResourceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _allocatedPercentageController = TextEditingController(text: '100');
  
  Project? _selectedProject;
  DateTime? _assignedFrom;
  DateTime? _assignedTo;
  static const String _assignedBy = 'admin'; // En una app real, esto vendría del usuario autenticado

  @override
  void initState() {
    super.initState();
    _assignedFrom = DateTime.now();
    _assignedTo = DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _notesController.dispose();
    _allocatedPercentageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asignar Recurso'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resource info card
              _buildResourceInfoCard(),
              const SizedBox(height: 24),
              
              // Assignment form
              _buildAssignmentForm(),
              
              const SizedBox(height: 32),
              
              // Action buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getResourceIcon(widget.resource.type),
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.resource.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.resource.typeDisplayName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Text(
                    widget.resource.statusDisplayName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.resource.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.resource.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
            if (widget.resource.department != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.business,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.resource.department!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'S/${widget.resource.costPerHour.toStringAsFixed(2)}/hora',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detalles de Asignación',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Project selection
        _buildProjectSelection(),
        const SizedBox(height: 16),
        
        // Date range
        _buildDateRange(),
        const SizedBox(height: 16),
        
        // Allocated percentage
        CustomTextField(
          controller: _allocatedPercentageController,
          label: 'Porcentaje de Asignación (%)',
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'El porcentaje es requerido';
            }
            final percentage = double.tryParse(value);
            if (percentage == null || percentage < 0 || percentage > 100) {
              return 'Ingresa un porcentaje válido (0-100)';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        
        // Notes
        CustomTextField(
          controller: _notesController,
          label: 'Notas (Opcional)',
          maxLines: 3,
          hint: 'Información adicional sobre la asignación...',
        ),
      ],
    );
  }

  Widget _buildProjectSelection() {
    return Consumer<ProjectProvider>(
      builder: (context, projectProvider, child) {
        final projects = projectProvider.projects
            .where((p) => p.status != ProjectStatus.completed)
            .toList();
        
        return DropdownButtonFormField<Project>(
          initialValue: _selectedProject,
          decoration: const InputDecoration(
            labelText: 'Proyecto',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.folder_open),
          ),
          items: projects.map((project) {
            return DropdownMenuItem(
              value: project,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    project.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  if (project.description.isNotEmpty)
                    Text(
                      project.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          validator: (value) {
            if (value == null) {
              return 'Selecciona un proyecto';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildDateRange() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de Inicio',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _assignedFrom != null
                        ? '${_assignedFrom!.day}/${_assignedFrom!.month}/${_assignedFrom!.year}'
                        : 'Seleccionar fecha',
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
                    labelText: 'Fecha de Fin',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.event),
                  ),
                  child: Text(
                    _assignedTo != null
                        ? '${_assignedTo!.day}/${_assignedTo!.month}/${_assignedTo!.year}'
                        : 'Seleccionar fecha',
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_assignedFrom != null && _assignedTo != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.blue[600],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Duración: ${_assignedTo!.difference(_assignedFrom!).inDays + 1} días',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                    ),
                  ),
                ),
                Text(
                  'Costo estimado: S/${_calculateEstimatedCost().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _assignResource,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Asignar Recurso'),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate 
          ? (_assignedFrom ?? DateTime.now())
          : (_assignedTo ?? DateTime.now().add(const Duration(days: 7))),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _assignedFrom = picked;
          // Ensure end date is after start date
          if (_assignedTo != null && _assignedTo!.isBefore(picked)) {
            _assignedTo = picked.add(const Duration(days: 1));
          }
        } else {
          _assignedTo = picked;
          // Ensure start date is before end date
          if (_assignedFrom != null && _assignedFrom!.isAfter(picked)) {
            _assignedFrom = picked.subtract(const Duration(days: 1));
          }
        }
      });
    }
  }

  double _calculateEstimatedCost() {
    if (_assignedFrom == null || _assignedTo == null) return 0.0;
    
    final duration = _assignedTo!.difference(_assignedFrom!);
    final percentage = double.tryParse(_allocatedPercentageController.text) ?? 100.0;
    final hours = duration.inDays * 8 * (percentage / 100); // Assuming 8 hours per day
    
    return widget.resource.costPerHour * hours;
  }

  void _assignResource() {
    if (!_formKey.currentState!.validate()) return;
    
    if (_assignedFrom == null || _assignedTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona las fechas de asignación'),
        ),
      );
      return;
    }
    
    if (_selectedProject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un proyecto'),
        ),
      );
      return;
    }

    final resourceProvider = context.read<ResourceProvider>();
    final percentage = double.parse(_allocatedPercentageController.text);
    
    // Check if resource is available for the selected period
    if (!resourceProvider.isResourceAvailable(
      widget.resource.id,
      _assignedFrom!,
      _assignedTo!,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El recurso no está disponible en el período seleccionado'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Assign the resource
    resourceProvider.assignResource(
      resourceId: widget.resource.id,
      projectId: _selectedProject!.id,
      assignedFrom: _assignedFrom!,
      assignedTo: _assignedTo!,
      allocatedPercentage: percentage,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      assignedBy: _assignedBy,
    );

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recurso "${widget.resource.name}" asignado exitosamente al proyecto "${_selectedProject!.name}"',
        ),
        backgroundColor: Colors.green,
      ),
    );

    // Navigate back
    Navigator.pop(context);
  }

  IconData _getResourceIcon(ResourceType type) {
    switch (type) {
      case ResourceType.equipment:
        return Icons.precision_manufacturing;
      case ResourceType.personnel:
        return Icons.person;
      case ResourceType.material:
        return Icons.inventory;
    }
  }
}