import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project_model.dart';
import '../providers/project_provider.dart';
import '../widgets/project_card.dart';
import '../widgets/project_statistics_widget.dart';
import '../styles/app_styles.dart';
import 'kanban_board_screen.dart';
import 'create_task_screen.dart';
// import 'project_detail_screen.dart'; // TODO: Create this screen
// import 'create_project_screen.dart'; // TODO: Create this screen

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _showStatistics = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Load sample data if no projects exist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
      if (projectProvider.projects.isEmpty) {
        projectProvider.loadSampleData();
      }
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Gestión de Proyectos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.blue[100],
          tabs: const [
            Tab(
              icon: Icon(Icons.list_alt),
              text: 'Proyectos',
            ),
            Tab(
              icon: Icon(Icons.view_kanban),
              text: 'Kanban',
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_showStatistics ? Icons.visibility_off : Icons.visibility),
            onPressed: () {
              setState(() {
                _showStatistics = !_showStatistics;
              });
            },
            tooltip: _showStatistics ? 'Ocultar estadísticas' : 'Mostrar estadísticas',
          ),
          IconButton(
            icon: const Icon(Icons.timeline),
            onPressed: () {
              Navigator.pushNamed(context, '/timeline');
            },
            tooltip: 'Ver Timeline',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
            tooltip: 'Buscar',
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, size: 20),
                    SizedBox(width: 8),
                    Text('Configuración'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download, size: 20),
                    SizedBox(width: 8),
                    Text('Exportar datos'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh, size: 20),
                    SizedBox(width: 8),
                    Text('Actualizar'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProjectsTab(),
          const KanbanBoardScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              // TODO: Replace with CreateProjectScreen when implemented
                builder: (context) => const CreateTaskScreen(),
            ),
          );
        },
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Proyecto'),
      ),
    );
  }

  Widget _buildProjectsTab() {
    return Consumer<ProjectProvider>(
      builder: (context, projectProvider, child) {
        return RefreshIndicator(
          onRefresh: () async {
            // Simulate refresh
            await Future.delayed(const Duration(seconds: 1));
          },
          child: CustomScrollView(
            slivers: [
              if (_showStatistics)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: ProjectStatisticsWidget(),
                  ),
                ),
              
              // Filters
              SliverToBoxAdapter(
                child: _buildFilters(projectProvider),
              ),
              
              // Projects list
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: projectProvider.filteredProjects.isEmpty
                    ? SliverFillRemaining(
                        child: _buildEmptyState(),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final project = projectProvider.filteredProjects[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: ProjectCard(
                                project: project,
                                onTap: () => _navigateToProjectDetail(project),
                                onEdit: () => _editProject(project),
                                onDelete: () => _deleteProject(project),
                              ),
                            );
                          },
                          childCount: projectProvider.filteredProjects.length,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilters(ProjectProvider projectProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ProjectStatus?>(
                  value: projectProvider.statusFilter,
                  hint: const Text('Estado'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem<ProjectStatus?>(
                      value: null,
                      child: Text('Todos los estados'),
                    ),
                    ...ProjectStatus.values.map(
                      (status) => DropdownMenuItem<ProjectStatus?>(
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
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    projectProvider.setStatusFilter(value);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () {
              projectProvider.clearFilters();
              _searchController.clear();
            },
            icon: const Icon(Icons.clear),
            tooltip: 'Limpiar filtros',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay proyectos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea tu primer proyecto para comenzar',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Navigate to CreateProjectScreen when implemented
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Funcionalidad de crear proyecto en desarrollo'),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Crear Proyecto'),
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
          onChanged: (value) {
            Provider.of<ProjectProvider>(context, listen: false)
                .setSearchQuery(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              Provider.of<ProjectProvider>(context, listen: false)
                  .setSearchQuery('');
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

  void _handleMenuAction(String action) {
    final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
    
    switch (action) {
      case 'settings':
        Navigator.pushNamed(context, '/project-settings');
        break;
      case 'export':
        _exportData(projectProvider);
        break;
      case 'refresh':
        projectProvider.loadSampleData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Datos actualizados'),
            backgroundColor: Colors.green,
          ),
        );
        break;
    }
  }

  void _exportData(ProjectProvider projectProvider) {
    final data = projectProvider.exportData();
    // In a real app, you would save this to a file or send to a server
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Datos exportados: ${data['projects'].length} proyectos, ${data['tasks'].length} tareas'),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _navigateToProjectDetail(Project project) {
    Provider.of<ProjectProvider>(context, listen: false).selectProject(project);
    // TODO: Navigate to ProjectDetailScreen when implemented
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Detalles del proyecto "${project.name}" en desarrollo'),
      ),
    );
  }

  void _editProject(Project project) {
    Navigator.push(
      context,
      MaterialPageRoute(
        // TODO: Replace with CreateProjectScreen when implemented
                builder: (context) => const CreateTaskScreen(),
      ),
    );
  }

  void _deleteProject(Project project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Proyecto'),
        content: Text('¿Estás seguro de que deseas eliminar el proyecto "${project.name}"?\n\nEsta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<ProjectProvider>(context, listen: false)
                  .deleteProject(project.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Proyecto "${project.name}" eliminado'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}