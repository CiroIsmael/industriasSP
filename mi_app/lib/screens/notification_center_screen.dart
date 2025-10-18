import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().refresh();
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
        title: const Text('Centro de Notificaciones'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              _buildSearchBar(),
              _buildTabBar(),
            ],
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () {
                      setState(() {
                        _showFilters = !_showFilters;
                      });
                    },
                  ),
                  if (provider.selectedTypeFilter != null ||
                      provider.selectedStatusFilter != null ||
                      provider.searchQuery.isNotEmpty)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mark_all_read',
                child: Row(
                  children: [
                    Icon(Icons.mark_email_read, size: 20),
                    SizedBox(width: 8),
                    Text('Marcar todo como leído'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Eliminar todas', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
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
                value: 'test',
                child: Row(
                  children: [
                    Icon(Icons.bug_report, size: 20),
                    SizedBox(width: 8),
                    Text('Notificación de prueba'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showFilters) _buildFiltersPanel(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllNotificationsTab(),
                _buildUnreadNotificationsTab(),
                _buildGroupedNotificationsTab(),
                _buildStatisticsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<NotificationProvider>().refresh(),
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Buscar notificaciones...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<NotificationProvider>().setSearchQuery('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.9),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        onChanged: (value) {
          context.read<NotificationProvider>().setSearchQuery(value);
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        return TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications, size: 16),
                  const SizedBox(width: 4),
                  Text('Todas (${provider.totalCount})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.mark_email_unread, size: 16),
                  const SizedBox(width: 4),
                  Text('No leídas (${provider.unreadCount})'),
                  if (provider.unreadCount > 0)
                    Container(
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${provider.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            const Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.group_work, size: 16),
                  SizedBox(width: 4),
                  Text('Agrupadas'),
                ],
              ),
            ),
            const Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.analytics, size: 16),
                  SizedBox(width: 4),
                  Text('Estadísticas'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFiltersPanel() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Filtros',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      provider.clearFilters();
                      _searchController.clear();
                    },
                    child: const Text('Limpiar filtros'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTypeFilterChips(provider),
                  _buildStatusFilterChips(provider),
                  _buildSortOptions(provider),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypeFilterChips(NotificationProvider provider) {
    return Wrap(
      spacing: 4,
      children: NotificationType.values.map((type) {
        final isSelected = provider.selectedTypeFilter == type;
        return FilterChip(
          label: Text(type.name.toUpperCase()),
          selected: isSelected,
          onSelected: (selected) {
            provider.setTypeFilter(selected ? type : null);
          },
          backgroundColor: Colors.white,
          selectedColor: Colors.blue.shade100,
          checkmarkColor: Colors.blue.shade700,
        );        }).toList(),
    );
  }

  Widget _buildStatusFilterChips(NotificationProvider provider) {
    return Wrap(
      spacing: 4,
      children: NotificationStatus.values.map((status) {
        final isSelected = provider.selectedStatusFilter == status;
        final statusText = {
          NotificationStatus.unread: 'No leídas',
          NotificationStatus.read: 'Leídas',
          NotificationStatus.archived: 'Archivadas',
          NotificationStatus.dismissed: 'Descartadas',
        }[status]!;
        
        return FilterChip(
          label: Text(statusText),
          selected: isSelected,
          onSelected: (selected) {
            provider.setStatusFilter(selected ? status : null);
          },
          backgroundColor: Colors.white,
          selectedColor: Colors.green.shade100,
          checkmarkColor: Colors.green.shade700,
        );
      }).toList(),
    );
  }

  Widget _buildSortOptions(NotificationProvider provider) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Ordenar por: '),
        DropdownButton<String>(
          value: provider.selectedSortBy,
          items: const [
            DropdownMenuItem(value: 'date', child: Text('Fecha')),
            DropdownMenuItem(value: 'priority', child: Text('Prioridad')),
            DropdownMenuItem(value: 'type', child: Text('Tipo')),
            DropdownMenuItem(value: 'status', child: Text('Estado')),
          ],
          onChanged: (value) {
            if (value != null) {
              provider.setSortBy(value);
            }
          },
        ),
        IconButton(
          icon: Icon(
            provider.sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
          ),
          onPressed: () {
            provider.setSortBy(provider.selectedSortBy, ascending: !provider.sortAscending);
          },
        ),
      ],
    );
  }

  Widget _buildAllNotificationsTab() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  provider.error!,
                  style: TextStyle(color: Colors.red.shade700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => provider.refresh(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (provider.notifications.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No hay notificaciones',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: provider.notifications.length,
            itemBuilder: (context, index) {
              final notification = provider.notifications[index];
              return _buildNotificationCard(notification, provider);
            },
          ),
        );
      },
    );
  }

  Widget _buildUnreadNotificationsTab() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        final unreadNotifications = provider.getUnreadNotifications();
        
        if (unreadNotifications.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.mark_email_read,
                  size: 64,
                  color: Colors.green,
                ),
                SizedBox(height: 16),
                Text(
                  'No hay notificaciones sin leer',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: unreadNotifications.length,
          itemBuilder: (context, index) {
            final notification = unreadNotifications[index];
            return _buildNotificationCard(notification, provider);
          },
        );
      },
    );
  }

  Widget _buildGroupedNotificationsTab() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        final groups = provider.groupedNotifications;
        
        if (groups.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.group_work,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No hay notificaciones agrupadas',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            final group = groups[index];
            return _buildNotificationGroupCard(group, provider);
          },
        );
      },
    );
  }

  Widget _buildStatisticsTab() {
    return Consumer<NotificationProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatisticsOverview(provider),
              const SizedBox(height: 24),
              _buildTypeStatistics(provider),
              const SizedBox(height: 24),
              _buildPriorityStatistics(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatisticsOverview(NotificationProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen General',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    provider.totalCount.toString(),
                    Icons.notifications,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Sin leer',
                    provider.unreadCount.toString(),
                    Icons.mark_email_unread,
                    Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Críticas',
                    provider.criticalCount.toString(),
                    Icons.priority_high,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Hoy',
                    provider.todayCount.toString(),
                    Icons.today,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeStatistics(NotificationProvider provider) {
    final typeStats = provider.typeStats;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Por Tipo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...typeStats.entries.map((entry) {
              final type = entry.key;
              final count = entry.value;
              final percentage = provider.totalCount > 0 
                  ? (count / provider.totalCount * 100).round()
                  : 0;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(type.typeIcon, color: type.typeColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(type.typeText),
                    ),
                    Text(
                      '$count ($percentage%)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityStatistics(NotificationProvider provider) {
    final priorityStats = provider.priorityStats;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Por Prioridad',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...priorityStats.entries.map((entry) {
              final priority = entry.key;
              final count = entry.value;
              final percentage = provider.totalCount > 0 
                  ? (count / provider.totalCount * 100).round()
                  : 0;
              
              final priorityColors = {
                NotificationPriority.low: Colors.green,
                NotificationPriority.medium: Colors.orange,
                NotificationPriority.high: Colors.red,
                NotificationPriority.critical: Colors.red.shade900,
              };
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: priorityColors[priority],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(priority.priorityText),
                    ),
                    Text(
                      '$count ($percentage%)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(AppNotification notification, NotificationProvider provider) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: notification.isUnread ? 2 : 1,
      child: InkWell(
        onTap: () {
          if (notification.isUnread) {
            provider.markAsRead(notification.id);
          }
          _showNotificationDetails(notification, provider);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: notification.isUnread
                ? Border.all(color: Colors.blue.shade300, width: 1)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      notification.typeIcon,
                      color: notification.typeColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontWeight: notification.isUnread 
                              ? FontWeight.bold 
                              : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (notification.isCritical)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'CRÍTICA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      notification.timeAgo,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 16),
                      onSelected: (action) => _handleNotificationAction(action, notification, provider),
                      itemBuilder: (context) => [
                        if (notification.isUnread)
                          const PopupMenuItem(
                            value: 'mark_read',
                            child: Text('Marcar como leída'),
                          ),
                        const PopupMenuItem(
                          value: 'archive',
                          child: Text('Archivar'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Eliminar', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  notification.message,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (notification.actions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: notification.actions.take(2).map((action) {
                      return OutlinedButton.icon(
                        onPressed: () => _handleNotificationActionButton(action, notification),
                        icon: Icon(action.icon ?? Icons.touch_app, size: 16),
                        label: Text(action.title),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationGroupCard(NotificationGroup group, NotificationProvider provider) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ExpansionTile(
        leading: Icon(
          Icons.group_work,
          color: group.hasUnread ? Colors.blue : Colors.grey,
        ),
        title: Text(
          group.title,
          style: TextStyle(
            fontWeight: group.hasUnread ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          '${group.totalCount} notificaciones • ${group.unreadCount} sin leer',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        trailing: group.hasUnread
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 20,
                  minHeight: 20,
                ),
                child: Text(
                  '${group.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            : null,
        children: group.notifications.map((notification) {          return _buildNotificationCard(notification, provider);        }).toList(),
      ),
    );
  }

  void _handleMenuAction(String action) {
    final provider = context.read<NotificationProvider>();
    
    switch (action) {
      case 'mark_all_read':
        provider.markAllAsRead();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todas las notificaciones marcadas como leídas')),
        );
        break;
      case 'delete_all':
        _showDeleteAllConfirmation();
        break;
      case 'settings':
        _showNotificationSettings();
        break;
      case 'test':
        provider.testNotification();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notificación de prueba enviada')),
        );
        break;
    }
  }

  void _handleNotificationAction(String action, AppNotification notification, NotificationProvider provider) {
    switch (action) {
      case 'mark_read':
        provider.markAsRead(notification.id);
        break;
      case 'archive':
        provider.archiveNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notificación archivada')),
        );
        break;
      case 'delete':
        provider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notificación eliminada')),
        );
        break;
    }
  }

  void _handleNotificationActionButton(NotificationAction action, AppNotification notification) {
    // Handle notification action buttons
    if (action.actionUrl != null) {
      // Navigate to the specified URL/route
      Navigator.pushNamed(context, action.actionUrl!);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Acción: ${action.title}')),
    );
  }

  void _showNotificationDetails(AppNotification notification, NotificationProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(notification.typeIcon, color: notification.typeColor),
            const SizedBox(width: 8),
            Expanded(child: Text(notification.title)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(notification.message),
              const SizedBox(height: 16),
              _buildDetailRow('Tipo', notification.typeText),
              _buildDetailRow('Prioridad', notification.priorityText),
              _buildDetailRow('Estado', notification.status.name),
              _buildDetailRow('Creado', notification.createdAt.toString()),
              if (notification.readAt != null)
                _buildDetailRow('Leído', notification.readAt.toString()),
              if (notification.category != null)
                _buildDetailRow('Categoría', notification.category!),
            ],
          ),
        ),
        actions: [
          if (notification.isUnread)
            TextButton(
              onPressed: () {
                provider.markAsRead(notification.id);
                Navigator.pop(context);
              },
              child: const Text('Marcar como leída'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showDeleteAllConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que quieres eliminar todas las notificaciones?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotificationProvider>().deleteAllNotifications();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Todas las notificaciones eliminadas')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar todas'),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings() {
    // This would show a settings dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración de Notificaciones'),
        content: const Text('Configuración de notificaciones próximamente...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

// Extension to add missing methods to enums
extension NotificationTypeExtension on NotificationType {
  IconData get typeIcon {
    switch (this) {
      case NotificationType.info:
        return Icons.info;
      case NotificationType.warning:
        return Icons.warning;
      case NotificationType.error:
        return Icons.error;
      case NotificationType.success:
        return Icons.check_circle;
      case NotificationType.reminder:
        return Icons.schedule;
      case NotificationType.alert:
        return Icons.notification_important;
      case NotificationType.system:
        return Icons.settings;
      case NotificationType.production:
        return Icons.precision_manufacturing;
      case NotificationType.maintenance:
        return Icons.build;
      case NotificationType.quality:
        return Icons.verified;
    }
  }

  Color get typeColor {
    switch (this) {
      case NotificationType.info:
        return Colors.blue;
      case NotificationType.warning:
        return Colors.orange;
      case NotificationType.error:
        return Colors.red;
      case NotificationType.success:
        return Colors.green;
      case NotificationType.reminder:
        return Colors.purple;
      case NotificationType.alert:
        return Colors.red.shade700;
      case NotificationType.system:
        return Colors.grey;
      case NotificationType.production:
        return Colors.indigo;
      case NotificationType.maintenance:
        return Colors.amber;
      case NotificationType.quality:
        return Colors.teal;
    }
  }

  String get typeText {
    switch (this) {
      case NotificationType.info:
        return 'Información';
      case NotificationType.warning:
        return 'Advertencia';
      case NotificationType.error:
        return 'Error';
      case NotificationType.success:
        return 'Éxito';
      case NotificationType.reminder:
        return 'Recordatorio';
      case NotificationType.alert:
        return 'Alerta';
      case NotificationType.system:
        return 'Sistema';
      case NotificationType.production:
        return 'Producción';
      case NotificationType.maintenance:
        return 'Mantenimiento';
      case NotificationType.quality:
        return 'Calidad';
    }
  }
}

extension NotificationPriorityExtension on NotificationPriority {
  String get priorityText {
    switch (this) {
      case NotificationPriority.low:
        return 'Baja';
      case NotificationPriority.medium:
        return 'Media';
      case NotificationPriority.high:
        return 'Alta';
      case NotificationPriority.critical:
        return 'Crítica';
    }
  }
}