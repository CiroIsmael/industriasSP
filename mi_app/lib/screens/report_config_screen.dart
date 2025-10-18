import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/report_model.dart';
import '../providers/report_provider.dart';

class ReportConfigScreen extends StatefulWidget {
  final ReportConfig? config;
  
  const ReportConfigScreen({super.key, this.config});

  @override
  State<ReportConfigScreen> createState() => _ReportConfigScreenState();
}

class _ReportConfigScreenState extends State<ReportConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  
  ReportType _selectedType = ReportType.projectSummary;
  ReportPeriod _selectedPeriod = ReportPeriod.monthly;
  bool _autoGenerate = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.config != null;
    
    if (_isEditing) {
      _nameController.text = widget.config!.name;
      _selectedType = widget.config!.type;
      _selectedPeriod = widget.config!.period;
      _autoGenerate = widget.config!.autoGenerate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Configuración' : 'Nueva Configuración'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _saveConfig,
            child: const Text(
              'Guardar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la configuración',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              

              
              // Report Type Selection
              Text(
                'Tipo de Reporte',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ReportType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return FilterChip(
                    label: Text(_getReportTypeDisplayName(type)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type;
                      });
                    },
                    selectedColor: Colors.blue[100],
                    checkmarkColor: Colors.blue[700],
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              
              // Period Selection
              Text(
                'Período de Generación',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ReportPeriod>(
                initialValue: _selectedPeriod,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                items: ReportPeriod.values.where((period) => period != ReportPeriod.custom).map((period) {
                  return DropdownMenuItem(
                    value: period,
                    child: Text(_getPeriodDisplayName(period)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedPeriod = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),
              
              // Auto Generate Switch
              Card(
                child: SwitchListTile(
                  title: const Text('Generación Automática'),
                  subtitle: const Text('Generar reportes automáticamente según el período configurado'),
                  value: _autoGenerate,
                  onChanged: (value) {
                    setState(() {
                      _autoGenerate = value;
                    });
                  },
                  secondary: const Icon(Icons.schedule),
                ),
              ),
              const SizedBox(height: 32),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveConfig,
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Actualizar Configuración' : 'Crear Configuración'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getReportTypeDisplayName(ReportType type) {
    switch (type) {
      case ReportType.projectSummary:
        return 'Resumen de Proyectos';
      case ReportType.resourceUtilization:
        return 'Utilización de Recursos';
      case ReportType.taskProgress:
        return 'Progreso de Tareas';
      case ReportType.costAnalysis:
        return 'Análisis de Costos';
      case ReportType.timeTracking:
        return 'Seguimiento de Tiempo';
      case ReportType.performance:
        return 'Rendimiento';
    }
  }

  String _getPeriodDisplayName(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.daily:
        return 'Diario';
      case ReportPeriod.weekly:
        return 'Semanal';
      case ReportPeriod.monthly:
        return 'Mensual';
      case ReportPeriod.quarterly:
        return 'Trimestral';
      case ReportPeriod.yearly:
        return 'Anual';
      case ReportPeriod.custom:
        return 'Personalizado';
    }
  }

  void _saveConfig() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    
    try {
      final config = ReportConfig(
        id: _isEditing ? widget.config!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        type: _selectedType,
        period: _selectedPeriod,
        autoGenerate: _autoGenerate,
        createdAt: _isEditing ? widget.config!.createdAt : DateTime.now(),
        lastGenerated: _isEditing ? widget.config!.lastGenerated : null,
      );

      if (_isEditing) {
        await reportProvider.updateReportConfig(config);
      } else {
        await reportProvider.addReportConfig(config);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Configuración actualizada' : 'Configuración creada'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar configuración: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}