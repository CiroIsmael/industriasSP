import 'package:flutter/material.dart';
import '../models/production_event.dart';

class ProductionCalendarProvider with ChangeNotifier {
  List<ProductionEvent> _events = [];
  List<ProductionShift> _shifts = [];
  ProductionCalendarSettings _settings = ProductionCalendarSettings();
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();
  String _selectedArea = 'all';
  ProductionEventStatus? _selectedStatus;

  // Getters
  List<ProductionEvent> get events => _events;
  List<ProductionShift> get shifts => _shifts;
  ProductionCalendarSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;
  String get selectedArea => _selectedArea;
  ProductionEventStatus? get selectedStatus => _selectedStatus;

  // Filtered events
  List<ProductionEvent> get filteredEvents {
    var filtered = _events;
    
    if (_selectedArea != 'all') {
      filtered = filtered.where((event) => event.area.toLowerCase() == _selectedArea).toList();
    }
    
    if (_selectedStatus != null) {
      filtered = filtered.where((event) => event.status == _selectedStatus).toList();
    }
    
    return filtered;
  }

  // Events for specific date
  List<ProductionEvent> getEventsForDate(DateTime date) {
    return filteredEvents.where((event) {
      return event.date.year == date.year &&
             event.date.month == date.month &&
             event.date.day == date.day;
    }).toList();
  }

  // Events for date range
  List<ProductionEvent> getEventsForDateRange(DateTime start, DateTime end) {
    return filteredEvents.where((event) {
      return event.date.isAfter(start.subtract(const Duration(days: 1))) &&
             event.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  // Today's events
  List<ProductionEvent> get todayEvents {
    final today = DateTime.now();
    return getEventsForDate(today);
  }

  // Active events (currently running)
  List<ProductionEvent> get activeEvents {
    return _events.where((event) => event.isActive).toList();
  }

  // Upcoming events (next 7 days)
  List<ProductionEvent> get upcomingEvents {
    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));
    return getEventsForDateRange(now, nextWeek)
        .where((event) => event.status == ProductionEventStatus.scheduled)
        .toList();
  }

  // Overdue events
  List<ProductionEvent> get overdueEvents {
    return _events.where((event) {
      return event.isPast && 
             (event.status == ProductionEventStatus.scheduled || 
              event.status == ProductionEventStatus.inProgress);
    }).toList();
  }

  // Statistics
  Map<String, int> get eventsByStatus {
    final stats = <String, int>{};
    for (final status in ProductionEventStatus.values) {
      stats[status.displayName] = _events.where((event) => event.status == status).length;
    }
    return stats;
  }

  Map<String, int> get eventsByArea {
    final stats = <String, int>{};
    for (final event in _events) {
      stats[event.area] = (stats[event.area] ?? 0) + 1;
    }
    return stats;
  }

  double get completionRate {
    if (_events.isEmpty) return 0.0;
    final completed = _events.where((event) => event.status == ProductionEventStatus.completed).length;
    return (completed / _events.length) * 100;
  }

  // Constructor
  ProductionCalendarProvider() {
    _loadInitialData();
  }

  // Load initial sample data
  Future<void> _loadInitialData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 1500));
      
      _events = _generateSampleEvents();
      _shifts = _generateSampleShifts();
      _settings = ProductionCalendarSettings(
        showWeekends: true,
        defaultView: 'month',
        shifts: _shifts,
        areaColors: {
          'Producción': Colors.blue,
          'Mantenimiento': Colors.orange,
          'Calidad': Colors.green,
          'Logística': Colors.purple,
        },
        enableNotifications: true,
        reminderMinutes: 30,
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar los datos del calendario: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh data
  Future<void> refreshEvents() async {
    await _loadInitialData();
  }

  // Filter methods
  void setSelectedArea(String area) {
    _selectedArea = area;
    notifyListeners();
  }

  void setSelectedStatus(ProductionEventStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void clearFilters() {
    _selectedArea = 'all';
    _selectedStatus = null;
    notifyListeners();
  }

  // Event management
  Future<void> addEvent(ProductionEvent event) async {
    try {
      _events.add(event);
      _events.sort((a, b) => a.date.compareTo(b.date));
      notifyListeners();
    } catch (e) {
      _error = 'Error al agregar evento: $e';
      notifyListeners();
    }
  }

  Future<void> updateEvent(ProductionEvent updatedEvent) async {
    try {
      final index = _events.indexWhere((event) => event.id == updatedEvent.id);
      if (index != -1) {
        _events[index] = updatedEvent;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar evento: $e';
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      _events.removeWhere((event) => event.id == eventId);
      notifyListeners();
    } catch (e) {
      _error = 'Error al eliminar evento: $e';
      notifyListeners();
    }
  }

  Future<void> updateEventStatus(String eventId, ProductionEventStatus newStatus) async {
    try {
      final index = _events.indexWhere((event) => event.id == eventId);
      if (index != -1) {
        _events[index] = _events[index].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar estado del evento: $e';
      notifyListeners();
    }
  }

  // Settings management
  Future<void> updateSettings(ProductionCalendarSettings newSettings) async {
    try {
      _settings = newSettings;
      notifyListeners();
    } catch (e) {
      _error = 'Error al actualizar configuración: $e';
      notifyListeners();
    }
  }

  // Shift management
  Future<void> addShift(ProductionShift shift) async {
    try {
      _shifts.add(shift);
      notifyListeners();
    } catch (e) {
      _error = 'Error al agregar turno: $e';
      notifyListeners();
    }
  }

  Future<void> updateShift(ProductionShift updatedShift) async {
    try {
      final index = _shifts.indexWhere((shift) => shift.id == updatedShift.id);
      if (index != -1) {
        _shifts[index] = updatedShift;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar turno: $e';
      notifyListeners();
    }
  }

  Future<void> deleteShift(String shiftId) async {
    try {
      _shifts.removeWhere((shift) => shift.id == shiftId);
      notifyListeners();
    } catch (e) {
      _error = 'Error al eliminar turno: $e';
      notifyListeners();
    }
  }

  // Get shift for specific time
  ProductionShift? getShiftForTime(DateTime dateTime) {
    final timeString = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    
    for (final shift in _shifts.where((s) => s.isActive && s.isWorkDay(dateTime))) {
      final startTime = shift._parseTime(shift.startTime);
      final endTime = shift._parseTime(shift.endTime);
      final currentTime = shift._parseTime(timeString);
      
      if (currentTime.isAfter(startTime) && currentTime.isBefore(endTime)) {
        return shift;
      }
    }
    
    return null;
  }

  // Generate sample data
  List<ProductionEvent> _generateSampleEvents() {
    final now = DateTime.now();
    final events = <ProductionEvent>[];
    
    // Generate events for the next 30 days
    for (int i = -7; i < 30; i++) {
      final date = now.add(Duration(days: i));
      
      // Skip weekends for some events
      if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
        if (i % 3 != 0) continue;
      }
      
      // Generate 1-3 events per day
      final eventCount = (i % 4) + 1;
      
      for (int j = 0; j < eventCount; j++) {
        final eventId = 'event_${date.millisecondsSinceEpoch}_$j';
        final areas = ['Producción', 'Mantenimiento', 'Calidad', 'Logística'];
        final area = areas[j % areas.length];
        
        final startHour = 8 + (j * 3);
        final endHour = startHour + 2;
        
        ProductionEventStatus status;
        if (i < -2) {
          status = ProductionEventStatus.completed;
        } else if (i < 0) {
          status = [ProductionEventStatus.completed, ProductionEventStatus.delayed][j % 2];
        } else if (i == 0 && j == 0) {
          status = ProductionEventStatus.inProgress;
        } else {
          status = ProductionEventStatus.scheduled;
        }
        
        events.add(ProductionEvent(
          id: eventId,
          title: _getEventTitle(area, j),
          description: _getEventDescription(area, j),
          date: date,
          startTime: '${startHour.toString().padLeft(2, '0')}:00',
          endTime: '${endHour.toString().padLeft(2, '0')}:00',
          area: area,
          status: status,
          assignedTo: _getAssignedPerson(j),
          resources: _getEventResources(area, j),
          createdAt: now.subtract(Duration(days: 10 - i)),
          priority: (j % 3) + 1,
          notes: j % 4 == 0 ? 'Evento con notas adicionales' : null,
        ));
      }
    }
    
    return events;
  }

  List<ProductionShift> _generateSampleShifts() {
    return [
      ProductionShift(
        id: 'shift_morning',
        name: 'Turno Mañana',
        startTime: '06:00',
        endTime: '14:00',
        workDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
      ),
      ProductionShift(
        id: 'shift_afternoon',
        name: 'Turno Tarde',
        startTime: '14:00',
        endTime: '22:00',
        workDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
      ),
      ProductionShift(
        id: 'shift_night',
        name: 'Turno Noche',
        startTime: '22:00',
        endTime: '06:00',
        workDays: ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday'],
      ),
    ];
  }

  String _getEventTitle(String area, int index) {
    final titles = {
      'Producción': [
        'Producción Lote A-001',
        'Ensamblaje Producto X',
        'Control de Calidad Línea 1',
        'Preparación Máquina CNC',
      ],
      'Mantenimiento': [
        'Mantenimiento Preventivo M1',
        'Calibración Equipos',
        'Inspección Seguridad',
        'Limpieza General',
      ],
      'Calidad': [
        'Auditoría Calidad',
        'Pruebas de Resistencia',
        'Certificación ISO',
        'Análisis de Defectos',
      ],
      'Logística': [
        'Recepción Materiales',
        'Despacho Productos',
        'Inventario Almacén',
        'Planificación Rutas',
      ],
    };
    
    final areaTitles = titles[area] ?? ['Evento Genérico'];
    return areaTitles[index % areaTitles.length];
  }

  String? _getEventDescription(String area, int index) {
    if (index % 3 != 0) return null;
    
    final descriptions = {
      'Producción': 'Proceso de fabricación según especificaciones técnicas',
      'Mantenimiento': 'Actividades de mantenimiento programado para equipos',
      'Calidad': 'Verificación de estándares de calidad y normativas',
      'Logística': 'Gestión de materiales y productos terminados',
    };
    
    return descriptions[area];
  }

  String _getAssignedPerson(int index) {
    final persons = [
      'Juan Pérez',
      'María García',
      'Carlos López',
      'Ana Martínez',
      'Luis Rodríguez',
      'Carmen Sánchez',
    ];
    
    return persons[index % persons.length];
  }

  List<String> _getEventResources(String area, int index) {
    final resources = {
      'Producción': ['Máquina CNC-001', 'Operario Especializado', 'Materias Primas'],
      'Mantenimiento': ['Herramientas Especiales', 'Técnico Certificado', 'Repuestos'],
      'Calidad': ['Equipos de Medición', 'Inspector Calidad', 'Laboratorio'],
      'Logística': ['Montacargas', 'Conductor', 'Sistema WMS'],
    };
    
    final areaResources = resources[area] ?? ['Recurso Genérico'];
    return index % 2 == 0 ? areaResources.take(2).toList() : [areaResources.first];
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

// Extension to add _parseTime method to ProductionShift
extension ProductionShiftExtension on ProductionShift {
  DateTime _parseTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return DateTime(2000, 1, 1, hour, minute);
  }
}