import 'package:flutter/material.dart';

enum NotificationType {
  info,
  warning,
  error,
  success,
  reminder,
  alert,
  system,
  production,
  maintenance,
  quality,
}

enum NotificationPriority {
  low,
  medium,
  high,
  critical,
}

enum NotificationStatus {
  unread,
  read,
  archived,
  dismissed,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationPriority priority;
  final NotificationStatus status;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? scheduledAt;
  final String? actionUrl;
  final Map<String, dynamic>? data;
  final String? imageUrl;
  final String? category;
  final List<NotificationAction> actions;
  final bool persistent;
  final bool sound;
  final bool vibration;
  final String? groupKey;
  final int? badgeCount;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.readAt,
    this.scheduledAt,
    this.actionUrl,
    this.data,
    this.imageUrl,
    this.category,
    this.actions = const [],
    this.persistent = false,
    this.sound = true,
    this.vibration = true,
    this.groupKey,
    this.badgeCount,
  });

  // Getters
  bool get isRead => status == NotificationStatus.read;
  bool get isUnread => status == NotificationStatus.unread;
  bool get isArchived => status == NotificationStatus.archived;
  bool get isDismissed => status == NotificationStatus.dismissed;
  bool get isScheduled => scheduledAt != null && scheduledAt!.isAfter(DateTime.now());
  bool get isOverdue => scheduledAt != null && scheduledAt!.isBefore(DateTime.now()) && isUnread;
  bool get isCritical => priority == NotificationPriority.critical;
  bool get isHigh => priority == NotificationPriority.high;
  
  Duration get age => DateTime.now().difference(createdAt);
  
  String get timeAgo {
    final duration = age;
    if (duration.inDays > 0) {
      return '${duration.inDays}d';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return 'Ahora';
    }
  }

  Color get typeColor {
    switch (type) {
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

  IconData get typeIcon {
    switch (type) {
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

  String get priorityText {
    switch (priority) {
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

  String get typeText {
    switch (type) {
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

  // Copy with method
  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    NotificationPriority? priority,
    NotificationStatus? status,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? scheduledAt,
    String? actionUrl,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? category,
    List<NotificationAction>? actions,
    bool? persistent,
    bool? sound,
    bool? vibration,
    String? groupKey,
    int? badgeCount,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      actionUrl: actionUrl ?? this.actionUrl,
      data: data ?? this.data,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      actions: actions ?? this.actions,
      persistent: persistent ?? this.persistent,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      groupKey: groupKey ?? this.groupKey,
      badgeCount: badgeCount ?? this.badgeCount,
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.name,
      'priority': priority.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'scheduledAt': scheduledAt?.toIso8601String(),
      'actionUrl': actionUrl,
      'data': data,
      'imageUrl': imageUrl,
      'category': category,
      'actions': actions.map((a) => a.toJson()).toList(),
      'persistent': persistent,
      'sound': sound,
      'vibration': vibration,
      'groupKey': groupKey,
      'badgeCount': badgeCount,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      type: NotificationType.values.firstWhere((e) => e.name == json['type']),
      priority: NotificationPriority.values.firstWhere((e) => e.name == json['priority']),
      status: NotificationStatus.values.firstWhere((e) => e.name == json['status']),
      createdAt: DateTime.parse(json['createdAt']),
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
      scheduledAt: json['scheduledAt'] != null ? DateTime.parse(json['scheduledAt']) : null,
      actionUrl: json['actionUrl'],
      data: json['data'],
      imageUrl: json['imageUrl'],
      category: json['category'],
      actions: (json['actions'] as List<dynamic>? ?? [])
          .map((a) => NotificationAction.fromJson(a))
          .toList(),
      persistent: json['persistent'] ?? false,
      sound: json['sound'] ?? true,
      vibration: json['vibration'] ?? true,
      groupKey: json['groupKey'],
      badgeCount: json['badgeCount'],
    );
  }
}

class NotificationAction {
  final String id;
  final String title;
  final String? actionUrl;
  final Map<String, dynamic>? data;
  final bool destructive;
  final IconData? icon;

  const NotificationAction({
    required this.id,
    required this.title,
    this.actionUrl,
    this.data,
    this.destructive = false,
    this.icon,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'actionUrl': actionUrl,
      'data': data,
      'destructive': destructive,
      'icon': icon?.codePoint,
    };
  }

  factory NotificationAction.fromJson(Map<String, dynamic> json) {
    return NotificationAction(
      id: json['id'],
      title: json['title'],
      actionUrl: json['actionUrl'],
      data: json['data'],
      destructive: json['destructive'] ?? false,
      icon: json['icon'] != null ? IconData(json['icon']) : null,
    );
  }
}

class NotificationSettings {
  final bool enabled;
  final bool sound;
  final bool vibration;
  final bool showBadge;
  final Map<NotificationType, bool> typeSettings;
  final Map<NotificationPriority, bool> prioritySettings;
  final int maxNotifications;
  final int autoDeleteDays;
  final bool groupSimilar;
  final String defaultSound;
  final List<String> mutedCategories;
  final Map<String, bool> scheduleSettings; // quiet hours, etc.

  const NotificationSettings({
    this.enabled = true,
    this.sound = true,
    this.vibration = true,
    this.showBadge = true,
    this.typeSettings = const {},
    this.prioritySettings = const {},
    this.maxNotifications = 100,
    this.autoDeleteDays = 30,
    this.groupSimilar = true,
    this.defaultSound = 'default',
    this.mutedCategories = const [],
    this.scheduleSettings = const {},
  });

  NotificationSettings copyWith({
    bool? enabled,
    bool? sound,
    bool? vibration,
    bool? showBadge,
    Map<NotificationType, bool>? typeSettings,
    Map<NotificationPriority, bool>? prioritySettings,
    int? maxNotifications,
    int? autoDeleteDays,
    bool? groupSimilar,
    String? defaultSound,
    List<String>? mutedCategories,
    Map<String, bool>? scheduleSettings,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      showBadge: showBadge ?? this.showBadge,
      typeSettings: typeSettings ?? this.typeSettings,
      prioritySettings: prioritySettings ?? this.prioritySettings,
      maxNotifications: maxNotifications ?? this.maxNotifications,
      autoDeleteDays: autoDeleteDays ?? this.autoDeleteDays,
      groupSimilar: groupSimilar ?? this.groupSimilar,
      defaultSound: defaultSound ?? this.defaultSound,
      mutedCategories: mutedCategories ?? this.mutedCategories,
      scheduleSettings: scheduleSettings ?? this.scheduleSettings,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'sound': sound,
      'vibration': vibration,
      'showBadge': showBadge,
      'typeSettings': typeSettings.map((k, v) => MapEntry(k.name, v)),
      'prioritySettings': prioritySettings.map((k, v) => MapEntry(k.name, v)),
      'maxNotifications': maxNotifications,
      'autoDeleteDays': autoDeleteDays,
      'groupSimilar': groupSimilar,
      'defaultSound': defaultSound,
      'mutedCategories': mutedCategories,
      'scheduleSettings': scheduleSettings,
    };
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] ?? true,
      sound: json['sound'] ?? true,
      vibration: json['vibration'] ?? true,
      showBadge: json['showBadge'] ?? true,
      typeSettings: (json['typeSettings'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(
              NotificationType.values.firstWhere((e) => e.name == k), v)),
      prioritySettings: (json['prioritySettings'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(
              NotificationPriority.values.firstWhere((e) => e.name == k), v)),
      maxNotifications: json['maxNotifications'] ?? 100,
      autoDeleteDays: json['autoDeleteDays'] ?? 30,
      groupSimilar: json['groupSimilar'] ?? true,
      defaultSound: json['defaultSound'] ?? 'default',
      mutedCategories: List<String>.from(json['mutedCategories'] ?? []),
      scheduleSettings: Map<String, bool>.from(json['scheduleSettings'] ?? {}),
    );
  }
}

class NotificationGroup {
  final String key;
  final String title;
  final List<AppNotification> notifications;
  final DateTime lastUpdated;
  final int unreadCount;

  const NotificationGroup({
    required this.key,
    required this.title,
    required this.notifications,
    required this.lastUpdated,
    required this.unreadCount,
  });

  bool get hasUnread => unreadCount > 0;
  int get totalCount => notifications.length;
  AppNotification? get latestNotification => notifications.isNotEmpty ? notifications.first : null;
}