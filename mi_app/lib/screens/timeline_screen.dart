import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';
import '../widgets/project_timeline.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({Key? key}) : super(key: key);

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String _selectedFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeline de Proyectos'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('Todos los proyectos'),
              ),
              const PopupMenuItem(
                value: 'active',
                child: Text('Proyectos activos'),
              ),
              const PopupMenuItem(
                value: 'overdue',
                child: Text('Proyectos vencidos'),
              ),
              const PopupMenuItem(
                value: 'due_soon',
                child: Text('Vencen pronto'),
              ),
              const PopupMenuItem(
                value: 'completed',
                child: Text('Completados'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ProjectProvider>().loadProjects();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue[600]!,
              Colors.blue[50]!,
            ],
          ),
        ),
        child: Column(
          children: [
            // Filter chips
            Container(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('all', 'Todos', Icons.list),
                    const SizedBox(width: 8),
                    _buildFilterChip('active', 'Activos', Icons.play_arrow),
                    const SizedBox(width: 8),
                    _buildFilterChip('overdue', 'Vencidos', Icons.warning),
                    const SizedBox(width: 8),
                    _buildFilterChip('due_soon', 'Vencen pronto', Icons.schedule),
                    const SizedBox(width: 8),
                    _buildFilterChip('completed', 'Completados', Icons.check_circle),
                  ],
                ),
              ),
            ),
            // Timeline content
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Consumer<ProjectProvider>(
                  builder: (context, projectProvider, child) {
                    final filteredProjects = _getFilteredProjects(
                      projectProvider.projects,
                    );

                    if (projectProvider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    return ProjectTimeline(
                      projects: filteredProjects,
                      onProjectTap: _onProjectTap,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.go('/create-task');
        },
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, IconData icon) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : Colors.blue[600],
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.blue[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      selectedColor: Colors.blue[600],
      backgroundColor: Colors.white,
      side: BorderSide(
        color: Colors.blue[600]!,
        width: 1,
      ),
    );
  }

  List<Project> _getFilteredProjects(List<Project> projects) {
    List<Project> filtered = projects;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((project) {
        return project.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               project.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply status filter
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'active':
        filtered = filtered.where((project) {
          return project.status == ProjectStatus.inProgress ||
                 project.status == ProjectStatus.planning;
        }).toList();
        break;
      case 'overdue':
        filtered = filtered.where((project) {
          return project.endDate != null &&
                 project.endDate!.isBefore(now) &&
                 project.status != ProjectStatus.completed;
        }).toList();
        break;
      case 'due_soon':
        filtered = filtered.where((project) {
          return project.endDate != null &&
                 project.endDate!.isAfter(now) &&
                 project.endDate!.difference(now).inDays <= 7 &&
                 project.status != ProjectStatus.completed;
        }).toList();
        break;
      case 'completed':
        filtered = filtered.where((project) {
          return project.status == ProjectStatus.completed;
        }).toList();
        break;
      case 'all':
      default:
        // No additional filtering
        break;
    }

    return filtered;
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buscar Proyectos'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Nombre o descripción del proyecto...',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('Limpiar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = _searchController.text;
              });
              Navigator.pop(context);
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }

  void _onProjectTap(Project project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildProjectDetailsSheet(project),
    );
  }

  Widget _buildProjectDetailsSheet(Project project) {
    final now = DateTime.now();
    final isOverdue = project.endDate != null &&
                     project.endDate!.isBefore(now) &&
                     project.status != ProjectStatus.completed;
    final isDueSoon = project.endDate != null &&
                     project.endDate!.isAfter(now) &&
                     project.endDate!.difference(now).inDays <= 7;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: project.status.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          project.status.displayName,
                          style: TextStyle(
                            color: project.status.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (project.description.isNotEmpty) ...[
                    Text(
                      'Descripción',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Dates section
                  Text(
                    'Fechas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (project.startDate != null) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.play_arrow,
                          size: 20,
                          color: Colors.green[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Fecha de inicio: ${_formatDate(project.startDate!)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (project.endDate != null) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.flag,
                          size: 20,
                          color: isOverdue
                              ? Colors.red
                              : isDueSoon
                                  ? Colors.orange
                                  : Colors.blue[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Fecha de entrega: ${_formatDate(project.endDate!)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: isOverdue
                                ? Colors.red
                                : isDueSoon
                                    ? Colors.orange
                                    : Colors.black,
                            fontWeight: isOverdue || isDueSoon
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Progress section
                  if (project.progress > 0) ...[
                    Text(
                      'Progreso',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: project.progress / 100,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              project.status.color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${project.progress.toInt()}%',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Warning messages
                  if (isOverdue) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning,
                            color: Colors.red[600],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Este proyecto está vencido. Se requiere atención inmediata.',
                              style: TextStyle(
                                color: Colors.red[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (isDueSoon) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            color: Colors.orange[600],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Este proyecto vence pronto. Considera revisar el progreso.',
                              style: TextStyle(
                                color: Colors.orange[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}