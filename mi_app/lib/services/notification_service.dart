import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';

/// Servicio para manejar notificaciones push locales
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationProvider? _notificationProvider;
  bool _isInitialized = false;

  /// Inicializa el servicio de notificaciones
  Future<void> initialize(NotificationProvider notificationProvider) async {
    if (_isInitialized) return;

    _notificationProvider = notificationProvider;

    // Configuración para Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuración para iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Configuración general
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Inicializar el plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Solicitar permisos
    await _requestPermissions();

    _isInitialized = true;
  }

  /// Solicita permisos para notificaciones
  Future<bool> _requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final status = await Permission.notification.request();
      return status == PermissionStatus.granted;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final bool? result = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    }
    return true;
  }

  /// Maneja el tap en una notificación
  void _onNotificationTapped(NotificationResponse notificationResponse) {
    final payload = notificationResponse.payload;
    if (payload != null && _notificationProvider != null) {
      // Marcar notificación como leída
      _notificationProvider!.markAsRead(payload);
      
      // Aquí puedes agregar navegación específica basada en el payload
      _handleNotificationNavigation(payload);
    }
  }

  /// Maneja la navegación basada en el tipo de notificación
  void _handleNotificationNavigation(String notificationId) {
    // Implementar navegación específica según el tipo de notificación
    // Por ejemplo, navegar a diferentes pantallas según el contenido
  }

  /// Muestra una notificación local
  Future<void> showNotification(AppNotification notification) async {
    if (!_isInitialized) {
      debugPrint('NotificationService no está inicializado');
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      _getChannelId(notification.type),
      _getChannelName(notification.type),
      channelDescription: _getChannelDescription(notification.type),
      importance: _getImportance(notification.priority),
      priority: _getPriority(notification.priority),
      icon: '@mipmap/ic_launcher',
      color: _getNotificationColor(notification.type),
      enableVibration: notification.priority != NotificationPriority.low,
      playSound: notification.priority != NotificationPriority.low,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      notification.id.hashCode,
      notification.title,
      notification.message,
      notificationDetails,
      payload: notification.id,
    );
  }

  /// Programa una notificación para más tarde
  Future<void> scheduleNotification(
    AppNotification notification,
    DateTime scheduledDate,
  ) async {
    if (!_isInitialized) {
      debugPrint('NotificationService no está inicializado');
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      _getChannelId(notification.type),
      _getChannelName(notification.type),
      channelDescription: _getChannelDescription(notification.type),
      importance: _getImportance(notification.priority),
      priority: _getPriority(notification.priority),
    );

    const iosDetails = DarwinNotificationDetails();

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      notification.id.hashCode,
      notification.title,
      notification.message,
      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      payload: notification.id,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancela una notificación programada
  Future<void> cancelNotification(String notificationId) async {
    await _flutterLocalNotificationsPlugin.cancel(notificationId.hashCode);
  }

  /// Cancela todas las notificaciones
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Obtiene el ID del canal según el tipo de notificación
  String _getChannelId(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return 'info_channel';
      case NotificationType.warning:
        return 'warning_channel';
      case NotificationType.error:
        return 'error_channel';
      case NotificationType.success:
        return 'success_channel';
      case NotificationType.alert:
        return 'alerts_channel';
      case NotificationType.maintenance:
        return 'maintenance_channel';
      case NotificationType.production:
        return 'production_channel';
      case NotificationType.quality:
        return 'quality_channel';
      case NotificationType.system:
        return 'system_channel';
      case NotificationType.reminder:
        return 'reminder_channel';
    }
  }

  /// Obtiene el nombre del canal según el tipo de notificación
  String _getChannelName(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return 'Información';
      case NotificationType.warning:
        return 'Advertencias';
      case NotificationType.error:
        return 'Errores';
      case NotificationType.success:
        return 'Éxito';
      case NotificationType.alert:
        return 'Alertas';
      case NotificationType.maintenance:
        return 'Mantenimiento';
      case NotificationType.production:
        return 'Producción';
      case NotificationType.quality:
        return 'Calidad';
      case NotificationType.system:
        return 'Sistema';
      case NotificationType.reminder:
        return 'Recordatorios';
    }
  }

  /// Obtiene la descripción del canal según el tipo de notificación
  String _getChannelDescription(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return 'Notificaciones informativas generales';
      case NotificationType.warning:
        return 'Notificaciones de advertencias y precauciones';
      case NotificationType.error:
        return 'Notificaciones de errores y fallos del sistema';
      case NotificationType.success:
        return 'Notificaciones de operaciones exitosas';
      case NotificationType.alert:
        return 'Notificaciones de alertas críticas y advertencias';
      case NotificationType.maintenance:
        return 'Notificaciones de mantenimiento programado y correctivo';
      case NotificationType.production:
        return 'Notificaciones de producción y órdenes de trabajo';
      case NotificationType.quality:
        return 'Notificaciones de control de calidad';
      case NotificationType.system:
        return 'Notificaciones del sistema y actualizaciones';
      case NotificationType.reminder:
        return 'Recordatorios y tareas pendientes';
    }
  }

  /// Convierte la prioridad de la app a importancia de Android
  Importance _getImportance(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return Importance.low;
      case NotificationPriority.medium:
        return Importance.defaultImportance;
      case NotificationPriority.high:
        return Importance.high;
      case NotificationPriority.critical:
        return Importance.max;
    }
  }

  /// Convierte la prioridad de la app a prioridad de Android
  Priority _getPriority(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return Priority.low;
      case NotificationPriority.medium:
        return Priority.defaultPriority;
      case NotificationPriority.high:
        return Priority.high;
      case NotificationPriority.critical:
        return Priority.max;
    }
  }

  /// Obtiene el color de la notificación según el tipo
  Color? _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return const Color(0xFF2196F3); // Azul
      case NotificationType.warning:
        return const Color(0xFFFF9800); // Naranja
      case NotificationType.error:
        return const Color(0xFFFF5722); // Rojo
      case NotificationType.success:
        return const Color(0xFF4CAF50); // Verde
      case NotificationType.alert:
        return const Color(0xFFFF5722); // Rojo
      case NotificationType.maintenance:
        return const Color(0xFFFF9800); // Naranja
      case NotificationType.production:
        return const Color(0xFF2196F3); // Azul
      case NotificationType.quality:
        return const Color(0xFF4CAF50); // Verde
      case NotificationType.system:
        return const Color(0xFF9C27B0); // Púrpura
      case NotificationType.reminder:
        return const Color(0xFF607D8B); // Gris azulado
    }
  }

  /// Crea canales de notificación (solo Android)
  Future<void> createNotificationChannels() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final androidImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation == null) return;

    // Crear canales para cada tipo de notificación
    for (final type in NotificationType.values) {
      final channel = AndroidNotificationChannel(
        _getChannelId(type),
        _getChannelName(type),
        description: _getChannelDescription(type),
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      await androidImplementation.createNotificationChannel(channel);
    }
  }

  /// Obtiene las notificaciones pendientes
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  /// Verifica si las notificaciones están habilitadas
  Future<bool> areNotificationsEnabled() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final status = await Permission.notification.status;
      return status == PermissionStatus.granted;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final bool? result = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return result ?? false;
    }
    return true;
  }
}