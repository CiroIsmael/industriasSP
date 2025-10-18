import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/resource_provider.dart';
import '../models/resource_model.dart';
import '../widgets/resource_card.dart';
import '../widgets/custom_text_field.dart';
import '../styles/app_styles.dart';


class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Load resources when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResourceProvider>().loadResources();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Recursos'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppStyles.primaryColor, AppStyles.accentColor],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.all_inclusive), text: 'Todos'),
            Tab(icon: Icon(Icons.precision_manufacturing), text: 'Equipos'),
            Tab(icon: Icon(Icons.people), text: 'Personal'),
            Tab(icon: Icon(Icons.inventory), text: 'Materiales'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddResourceDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: CustomTextField(
              controller: _searchController,
              label: 'Buscar recursos',
              hint: 'Buscar recursos...',
              prefixIcon: Icons.search,
              onChanged: (value) {
                context.read<ResourceProvider>().setSearchQuery(value);
              },
            ),
          ),
          // Statistics bar
          _buildStatisticsBar(),
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildResourceList(null),
                _buildResourceList(ResourceType.equipment),
                _buildResourceList(ResourceType.personnel),
                _buildResourceList(ResourceType.material),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddResourceDialog,
        backgroundColor: AppStyles.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatisticsBar() {
    return Consumer<ResourceProvider>(builder: (context, provider, child) {
      final stats = provider.resourceCountByStatus;
      final totalCost = provider.totalResourceCost;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              'Disponibles',
              stats[ResourceStatus.available]?.toString() ?? '0',
              AppStyles.accentColor,
              Icons.check_circle,
            ),
            _buildStatItem(
              'Asignados',
              stats[ResourceStatus.assigned]?.toString() ?? '0',
              AppStyles.primaryColor,
              Icons.assignment,
            ),
            _buildStatItem(
              'Mantenimiento',
              stats[ResourceStatus.maintenance]?.toString() ?? '0',
              Colors.orange,
              Icons.build,
            ),
            _buildStatItem(
              'Costo/Hora',
              'S/${totalCost.toStringAsFixed(0)}',
              AppStyles.primaryColor,
              Icons.attach_money,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildResourceList(ResourceType? filterType) {
    return Consumer<ResourceProvider>(builder: (context, provider, child) {
      if (provider.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      List<Resource> resources;
      if (filterType != null) {
        resources = provider.getResourcesByType(filterType)
            .where((resource) {
              // Apply search filter
              if (provider.searchQuery.isNotEmpty) {
                final query = provider.searchQuery.toLowerCase();
                return resource.name.toLowerCase().contains(query) ||
                    resource.description.toLowerCase().contains(query) ||
                    (resource.department?.toLowerCase().contains(query) ?? false);
              }
              return true;
            }).toList();
      } else {
        resources = provider.filteredResources;
      }

      if (resources.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No hay recursos disponibles',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Agrega recursos para comenzar',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => provider.loadResources(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: resources.length,
          itemBuilder: (context, index) {
            final resource = resources[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ResourceCard(
                resource: resource,
                onTap: () => _showResourceDetails(resource),
                onEdit: () => _showEditResourceDialog(resource),
                onDelete: () => _showDeleteConfirmation(resource),
                onAssign: () => _showAssignResourceDialog(resource),
              ),
            );
          },
        ),
      );
    });
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtros'),
        content: Consumer<ResourceProvider>(builder: (context, provider, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estado:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ResourceStatus.values.map((status) {
                  final isSelected = provider.filterStatus == status;
                  return FilterChip(
                    label: Text(_getStatusDisplayName(status)),
                    selected: isSelected,
                    onSelected: (selected) {
                      provider.setStatusFilter(selected ? status : null);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Departamento:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: provider.filterDepartment,
                decoration: const InputDecoration(
                  hintText: 'Seleccionar departamento',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Todos los departamentos'),
                  ),
                  ...provider.departments.map((dept) => DropdownMenuItem(
                    value: dept,
                    child: Text(dept),
                  )),
                ],
                onChanged: (value) {
                  provider.setDepartmentFilter(value);
                },
              ),
            ],
          );
        }),
        actions: [
          TextButton(
            onPressed: () {
              context.read<ResourceProvider>().clearFilters();
              Navigator.pop(context);
            },
            child: const Text('Limpiar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showAddResourceDialog() {
    _showResourceDialog();
  }

  void _showEditResourceDialog(Resource resource) {
    _showResourceDialog(resource: resource);
  }

  void _showResourceDialog({Resource? resource}) {
    final isEditing = resource != null;
    final nameController = TextEditingController(text: resource?.name ?? '');
    final descriptionController = TextEditingController(text: resource?.description ?? '');
    final costController = TextEditingController(
      text: resource?.costPerHour.toString() ?? '',
    );
    final locationController = TextEditingController(text: resource?.location ?? '');
    final departmentController = TextEditingController(text: resource?.department ?? '');
    
    ResourceType selectedType = resource?.type ?? ResourceType.equipment;
    ResourceStatus selectedStatus = resource?.status ?? ResourceStatus.available;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEditing ? 'Editar Recurso' : 'Nuevo Recurso'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameController,
                  label: 'Nombre',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'El nombre es requerido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: descriptionController,
                  label: 'Descripción',
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ResourceType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                    border: OutlineInputBorder(),
                  ),
                  items: ResourceType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_getTypeDisplayName(type)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ResourceStatus>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Estado',
                    border: OutlineInputBorder(),
                  ),
                  items: ResourceStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(_getStatusDisplayName(status)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedStatus = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: costController,
                  label: 'Costo por Hora',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: locationController,
                  label: 'Ubicación',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: departmentController,
                  label: 'Departamento',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => _saveResource(
                context,
                resource,
                nameController.text,
                descriptionController.text,
                selectedType,
                selectedStatus,
                double.tryParse(costController.text) ?? 0.0,
                locationController.text,
                departmentController.text,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(isEditing ? 'Actualizar' : 'Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveResource(
    BuildContext context,
    Resource? existingResource,
    String name,
    String description,
    ResourceType type,
    ResourceStatus status,
    double costPerHour,
    String location,
    String department,
  ) {
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre es requerido')),
      );
      return;
    }

    final now = DateTime.now();
    final resource = Resource(
      id: existingResource?.id ?? now.millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      type: type,
      status: status,
      costPerHour: costPerHour,
      location: location.isEmpty ? null : location,
      department: department.isEmpty ? null : department,
      createdAt: existingResource?.createdAt ?? now,
      lastUpdated: now,
    );

    final provider = context.read<ResourceProvider>();
    if (existingResource != null) {
      provider.updateResource(resource);
    } else {
      provider.addResource(resource);
    }

    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existingResource != null
              ? 'Recurso actualizado exitosamente'
              : 'Recurso creado exitosamente',
        ),
      ),
    );
  }

  void _showResourceDetails(Resource resource) {
    Navigator.pushNamed(
      context,
      '/resource-details',
      arguments: resource,
    );
  }

  void _showDeleteConfirmation(Resource resource) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text(
          '¿Estás seguro de que deseas eliminar el recurso "${resource.name}"?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ResourceProvider>().deleteResource(resource.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recurso eliminado exitosamente'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showAssignResourceDialog(Resource resource) {
    if (!resource.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este recurso no está disponible para asignación'),
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/assign-resource',
      arguments: resource,
    );
  }

  String _getTypeDisplayName(ResourceType type) {
    switch (type) {
      case ResourceType.equipment:
        return 'Equipo';
      case ResourceType.personnel:
        return 'Personal';
      case ResourceType.material:
        return 'Material';
    }
  }

  String _getStatusDisplayName(ResourceStatus status) {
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
}