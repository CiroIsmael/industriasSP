import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  List<AppNotification> _filteredNotifications = [];
  NotificationSettings _settings = const NotificationSettings();
  bool _isLoading = false;
  String? _error;
  NotificationType? _selectedTypeFilter;
  NotificationStatus? _selectedStatusFilter;
  String _searchQuery = '';
  String _selectedSortBy = 'date';
  bool _sortAscending = false;
  Timer? _autoRefreshTimer;
  Timer? _cleanupTimer;

  // Getters
  List<AppNotification> get notifications => _filteredNotifications;
  List<AppNotification> get allNotifications => _notifications;
  NotificationSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  NotificationType? get selectedTypeFilter => _selectedTypeFilter;
  NotificationStatus? get selectedStatusFilter => _selectedStatusFilter;
  String get searchQuery => _searchQuery;
  String get selectedSortBy => _selectedSortBy;
  bool get sortAscending => _sortAscending;

  // Statistics
  int get totalCount => _notifications.length;
  int get unreadCount => _notifications.where((n) => n.isUnread).length;
  int get criticalCount => _notifications.where((n) => n.isCritical && n.isUnread).length;
  int get todayCount => _notifications.where((n) => 
      n.createdAt.isAfter(DateTime.now().subtract(const Duration(days: 1)))).length;

  Map<NotificationType, int> get typeStats {
    final stats = <NotificationType, int>{};
    for (final type in NotificationType.values) {
      stats[type] = _notifications.where((n) => n.type == type).length;
    }
    return stats;
  }

  Map<NotificationPriority, int> get priorityStats {
    final stats = <NotificationPriority, int>{};
    for (final priority in NotificationPriority.values) {
      stats[priority] = _notifications.where((n) => n.priority == priority).length;
    }
    return stats;
  }

  List<NotificationGroup> get groupedNotifications {
    if (!_settings.groupSimilar) {
      return _filteredNotifications.map((n) => NotificationGroup(
        key: n.id,
        title: n.title,
        notifications: [n],
        lastUpdated: n.createdAt,
        unreadCount: n.isUnread ? 1 : 0,
      )).toList();
    }

    final groups = <String, List<AppNotification>>{};
    for (final notification in _filteredNotifications) {
      final key = notification.groupKey ?? notification.type.name;
      groups[key] = groups[key] ?? [];
      groups[key]!.add(notification);
    }

    return groups.entries.map((entry) {
      final notifications = entry.value;
      notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return NotificationGroup(
        key: entry.key,
        title: notifications.first.category ?? notifications.first.typeText,
        notifications: notifications,
        lastUpdated: notifications.first.createdAt,
        unreadCount: notifications.where((n) => n.isUnread).length,
      );
    }).toList();
  }

  NotificationProvider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await loadSettings();
    await loadNotifications();
    await _generateSampleNotifications();
    _startAutoRefresh();
    _startCleanupTimer();
  }

  // Settings Management
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString('notification_settings');
      if (settingsJson != null) {
        _settings = NotificationSettings.fromJson(jsonDecode(settingsJson));
      }
    } catch (e) {
      debugPrint('Error loading notification settings: $e');
    }
  }

  Future<void> saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('notification_settings', jsonEncode(_settings.toJson()));
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving notification settings: $e');
    }
  }

  Future<void> updateSettings(NotificationSettings newSettings) async {
    _settings = newSettings;
    await saveSettings();
    _applyFilters();
  }

  // Notification Management
  Future<void> loadNotifications() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList('notifications') ?? [];
      _notifications = notificationsJson
          .map((json) => AppNotification.fromJson(jsonDecode(json)))
          .toList();
      _applyFilters();
      _error = null;
    } catch (e) {
      _error = 'Error cargando notificaciones: $e';
      debugPrint(_error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = _notifications
          .map((notification) => jsonEncode(notification.toJson()))
          .toList();
      await prefs.setStringList('notifications', notificationsJson);
    } catch (e) {
      debugPrint('Error saving notifications: $e');
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    // Check if notifications are enabled
    if (!_settings.enabled) return;
    
    // Check type and priority filters
    if (_settings.typeSettings[notification.type] == false) return;
    if (_settings.prioritySettings[notification.priority] == false) return;
    
    // Check muted categories
    if (notification.category != null && 
        _settings.mutedCategories.contains(notification.category)) {
      return;
    }

    _notifications.insert(0, notification);
    
    // Limit notifications count
    if (_notifications.length > _settings.maxNotifications) {
      _notifications = _notifications.take(_settings.maxNotifications).toList();
    }
    
    await saveNotifications();
    _applyFilters();
    
    // Show local notification if enabled
    if (_settings.enabled) {
      await _showLocalNotification(notification);
    }
  }

  Future<void> _showLocalNotification(AppNotification notification) async {
    try {
      await NotificationService().showNotification(notification);
    } catch (e) {
      debugPrint('Error showing local notification: $e');
    }
  }

  /// Programa una notificación para más tarde
  Future<void> scheduleNotification(AppNotification notification, DateTime scheduledDate) async {
    try {
      await NotificationService().scheduleNotification(notification, scheduledDate);
      await addNotification(notification.copyWith(
        scheduledAt: scheduledDate,
      ));
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Cancela una notificación programada
  Future<void> cancelScheduledNotification(String notificationId) async {
    try {
      await NotificationService().cancelNotification(notificationId);
    } catch (e) {
      debugPrint('Error canceling notification: $e');
    }
  }

  /// Verifica si las notificaciones están habilitadas en el sistema
  Future<bool> areNotificationsEnabled() async {
    try {
      return await NotificationService().areNotificationsEnabled();
    } catch (e) {
      debugPrint('Error checking notification permissions: $e');
      return false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(
        status: NotificationStatus.read,
        readAt: DateTime.now(),
      );
      await saveNotifications();
      _applyFilters();
    }
  }

  Future<void> markAllAsRead() async {
    final now = DateTime.now();
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i].isUnread) {
        _notifications[i] = _notifications[i].copyWith(
          status: NotificationStatus.read,
          readAt: now,
        );
      }
    }
    await saveNotifications();
    _applyFilters();
  }

  Future<void> archiveNotification(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(
        status: NotificationStatus.archived,
      );
      await saveNotifications();
      _applyFilters();
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    await saveNotifications();
    _applyFilters();
  }

  Future<void> deleteAllNotifications() async {
    _notifications.clear();
    await saveNotifications();
    _applyFilters();
  }

  Future<void> dismissNotification(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(
        status: NotificationStatus.dismissed,
      );
      await saveNotifications();
      _applyFilters();
    }
  }

  // Filtering and Sorting
  void setTypeFilter(NotificationType? type) {
    _selectedTypeFilter = type;
    _applyFilters();
  }

  void setStatusFilter(NotificationStatus? status) {
    _selectedStatusFilter = status;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setSortBy(String sortBy, {bool? ascending}) {
    _selectedSortBy = sortBy;
    if (ascending != null) {
      _sortAscending = ascending;
    }
    _applyFilters();
  }

  void clearFilters() {
    _selectedTypeFilter = null;
    _selectedStatusFilter = null;
    _searchQuery = '';
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = List<AppNotification>.from(_notifications);

    // Apply type filter
    if (_selectedTypeFilter != null) {
      filtered = filtered.where((n) => n.type == _selectedTypeFilter).toList();
    }

    // Apply status filter
    if (_selectedStatusFilter != null) {
      filtered = filtered.where((n) => n.status == _selectedStatusFilter).toList();
    }

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((n) => 
        n.title.toLowerCase().contains(query) ||
        n.message.toLowerCase().contains(query) ||
        n.typeText.toLowerCase().contains(query)
      ).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison;
      switch (_selectedSortBy) {
        case 'date':
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case 'priority':
          comparison = a.priority.index.compareTo(b.priority.index);
          break;
        case 'type':
          comparison = a.type.name.compareTo(b.type.name);
          break;
        case 'status':
          comparison = a.status.index.compareTo(b.status.index);
          break;
        default:
          comparison = a.createdAt.compareTo(b.createdAt);
      }
      return _sortAscending ? comparison : -comparison;
    });

    _filteredNotifications = filtered;
    notifyListeners();
  }

  // Auto-refresh and cleanup
  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _generateRandomNotification();
    });
  }

  void _startCleanupTimer() {
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(const Duration(hours: 24), (_) {
      _cleanupOldNotifications();
    });
  }

  Future<void> _cleanupOldNotifications() async {
    if (_settings.autoDeleteDays <= 0) return;
    
    final cutoffDate = DateTime.now().subtract(Duration(days: _settings.autoDeleteDays));
    final initialCount = _notifications.length;
    
    _notifications.removeWhere((n) => 
      n.createdAt.isBefore(cutoffDate) && 
      (n.isRead || n.isArchived || n.isDismissed)
    );
    
    if (_notifications.length != initialCount) {
      await saveNotifications();
      _applyFilters();
      debugPrint('Cleaned up ${initialCount - _notifications.length} old notifications');
    }
  }

  // Sample data generation
  Future<void> _generateSampleNotifications() async {
    if (_notifications.isNotEmpty) return;
    
    final sampleNotifications = [
      AppNotification(
        id: 'sample_1',
        title: 'Sistema Iniciado',
        message: 'El sistema de gestión industrial se ha iniciado correctamente.',
        type: NotificationType.system,
        priority: NotificationPriority.medium,
        status: NotificationStatus.unread,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        category: 'sistema',
      ),
      AppNotification(
        id: 'sample_2',
        title: 'Producción Completada',
        message: 'El lote #12345 ha sido completado exitosamente. 500 unidades producidas.',
        type: NotificationType.production,
        priority: NotificationPriority.high,
        status: NotificationStatus.unread,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        category: 'produccion',
        actions: [
          const NotificationAction(
            id: 'view_batch',
            title: 'Ver Lote',
            actionUrl: '/production/batch/12345',
            icon: Icons.visibility,
          ),
        ],
      ),
      AppNotification(
        id: 'sample_3',
        title: 'Mantenimiento Programado',
        message: 'Recordatorio: Mantenimiento de la máquina CNC-001 programado para mañana a las 08:00.',
        type: NotificationType.maintenance,
        priority: NotificationPriority.medium,
        status: NotificationStatus.unread,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        category: 'mantenimiento',
      ),
      AppNotification(
        id: 'sample_4',
        title: 'Alerta de Calidad',
        message: 'Se ha detectado una desviación en los parámetros de calidad del producto X.',
        type: NotificationType.quality,
        priority: NotificationPriority.critical,
        status: NotificationStatus.read,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        readAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 30)),
        category: 'calidad',
        persistent: true,
      ),
      AppNotification(
        id: 'sample_5',
        title: 'Eficiencia Mejorada',
        message: 'La línea de producción A ha superado el objetivo de eficiencia del 95%.',
        type: NotificationType.success,
        priority: NotificationPriority.medium,
        status: NotificationStatus.read,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        readAt: DateTime.now().subtract(const Duration(hours: 20)),
        category: 'eficiencia',
      ),
    ];

    for (final notification in sampleNotifications) {
      _notifications.add(notification);
    }
    
    await saveNotifications();
    _applyFilters();
  }

  void _generateRandomNotification() {
    final random = Random();
    final types = NotificationType.values;
    final priorities = NotificationPriority.values;
    
    final titles = [
      'Nueva orden de producción',
      'Mantenimiento completado',
      'Alerta de temperatura',
      'Objetivo de producción alcanzado',
      'Cambio de turno',
      'Inspección de calidad',
      'Actualización del sistema',
      'Reporte semanal disponible',
    ];
    
    final messages = [
      'Se ha creado una nueva orden de producción para el cliente ABC.',
      'El mantenimiento preventivo de la máquina ha sido completado.',
      'La temperatura en el área de producción ha excedido los límites.',
      'Se ha alcanzado el 100% del objetivo de producción diario.',
      'Cambio de turno programado en 30 minutos.',
      'Inspección de calidad programada para el siguiente lote.',
      'Nueva actualización del sistema disponible.',
      'El reporte semanal de producción está listo para revisión.',
    ];

    final notification = AppNotification(
      id: 'auto_${DateTime.now().millisecondsSinceEpoch}',
      title: titles[random.nextInt(titles.length)],
      message: messages[random.nextInt(messages.length)],
      type: types[random.nextInt(types.length)],
      priority: priorities[random.nextInt(priorities.length)],
      status: NotificationStatus.unread,
      createdAt: DateTime.now(),
      category: 'automatica',
    );

    addNotification(notification);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _cleanupTimer?.cancel();
    super.dispose();
  }

  // Utility methods
  Future<void> refresh() async {
    await loadNotifications();
  }

  Future<void> testNotification() async {
    final testNotification = AppNotification(
      id: 'test_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Notificación de Prueba',
      message: 'Esta es una notificación de prueba para verificar el funcionamiento del sistema.',
      type: NotificationType.info,
      priority: NotificationPriority.medium,
      status: NotificationStatus.unread,
      createdAt: DateTime.now(),
      category: 'prueba',
    );
    
    await addNotification(testNotification);
  }

  AppNotification? getNotificationById(String id) {
    try {
      return _notifications.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  List<AppNotification> getNotificationsByType(NotificationType type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  List<AppNotification> getUnreadNotifications() {
    return _notifications.where((n) => n.isUnread).toList();
  }

  List<AppNotification> getCriticalNotifications() {
    return _notifications.where((n) => n.isCritical && n.isUnread).toList();
  }
}