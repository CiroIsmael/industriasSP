import 'package:flutter/material.dart';
import '../models/efficiency_model.dart';

class EfficiencyProvider with ChangeNotifier {
  List<EfficiencyIndicator> _indicators = [];
  List<EfficiencyAlert> _alerts = [];
  bool _isLoading = false;
  String? _error;

  List<EfficiencyIndicator> get indicators => _indicators;
  List<EfficiencyAlert> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<EfficiencyIndicator> get areaIndicators => 
      _indicators.where((indicator) => indicator.type == 'area').toList();

  List<EfficiencyIndicator> get machineIndicators => 
      _indicators.where((indicator) => indicator.type == 'machine').toList();

  List<EfficiencyAlert> get unreadAlerts => 
      _alerts.where((alert) => !alert.isRead).toList();

  List<EfficiencyAlert> get criticalAlerts => 
      _alerts.where((alert) => alert.level == AlertLevel.critical).toList();

  EfficiencyProvider() {
    _loadSampleData();
  }

  void _loadSampleData() {
    _isLoading = true;
    notifyListeners();

    // Simular carga de datos
    Future.delayed(const Duration(milliseconds: 500), () {
      _indicators = _generateSampleIndicators();
      _alerts = _generateSampleAlerts();
      _isLoading = false;
      notifyListeners();
    });
  }

  List<EfficiencyIndicator> _generateSampleIndicators() {
    final now = DateTime.now();
    
    return [
      // Indicadores por área
      EfficiencyIndicator(
        id: 'area_1',
        name: 'Área de Producción A',
        type: 'area',
        currentValue: 85.5,
        targetValue: 90.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 15)),
        history: _generateHistory(85.5, 30),
        alertLevel: AlertLevel.warning,
        description: 'Línea principal de ensamblaje',
      ),
      EfficiencyIndicator(
        id: 'area_2',
        name: 'Área de Producción B',
        type: 'area',
        currentValue: 92.3,
        targetValue: 88.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 8)),
        history: _generateHistory(92.3, 30),
        alertLevel: AlertLevel.good,
        description: 'Línea de acabados',
      ),
      EfficiencyIndicator(
        id: 'area_3',
        name: 'Área de Control de Calidad',
        type: 'area',
        currentValue: 78.1,
        targetValue: 85.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 22)),
        history: _generateHistory(78.1, 30),
        alertLevel: AlertLevel.critical,
        description: 'Inspección y pruebas',
      ),
      
      // Indicadores por máquina
      EfficiencyIndicator(
        id: 'machine_1',
        name: 'Torno CNC-001',
        type: 'machine',
        currentValue: 87.8,
        targetValue: 85.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 5)),
        history: _generateHistory(87.8, 30),
        alertLevel: AlertLevel.good,
        description: 'Mecanizado de precisión',
      ),
      EfficiencyIndicator(
        id: 'machine_2',
        name: 'Prensa Hidráulica PH-205',
        type: 'machine',
        currentValue: 73.2,
        targetValue: 80.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 12)),
        history: _generateHistory(73.2, 30),
        alertLevel: AlertLevel.warning,
        description: 'Conformado de piezas',
      ),
      EfficiencyIndicator(
        id: 'machine_3',
        name: 'Robot Soldador RS-150',
        type: 'machine',
        currentValue: 94.5,
        targetValue: 90.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 3)),
        history: _generateHistory(94.5, 30),
        alertLevel: AlertLevel.good,
        description: 'Soldadura automatizada',
      ),
      EfficiencyIndicator(
        id: 'machine_4',
        name: 'Fresadora FM-320',
        type: 'machine',
        currentValue: 65.8,
        targetValue: 75.0,
        unit: '%',
        lastUpdated: now.subtract(const Duration(minutes: 18)),
        history: _generateHistory(65.8, 30),
        alertLevel: AlertLevel.critical,
        description: 'Mecanizado de componentes',
      ),
    ];
  }

  List<EfficiencyDataPoint> _generateHistory(double currentValue, int days) {
    final history = <EfficiencyDataPoint>[];
    final now = DateTime.now();
    
    for (int i = days; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final variation = (currentValue * 0.1) * (0.5 - (i % 10) / 20);
      final value = currentValue + variation;
      
      history.add(EfficiencyDataPoint(
        timestamp: date,
        value: value.clamp(0, 100),
      ));
    }
    
    return history;
  }

  List<EfficiencyAlert> _generateSampleAlerts() {
    final now = DateTime.now();
    
    return [
      EfficiencyAlert(
        id: 'alert_1',
        indicatorId: 'area_3',
        indicatorName: 'Área de Control de Calidad',
        level: AlertLevel.critical,
        message: 'Eficiencia por debajo del 80%. Revisar procesos inmediatamente.',
        timestamp: now.subtract(const Duration(minutes: 22)),
        isRead: false,
        actionRequired: 'Inspeccionar equipos y revisar procedimientos',
      ),
      EfficiencyAlert(
        id: 'alert_2',
        indicatorId: 'machine_4',
        indicatorName: 'Fresadora FM-320',
        level: AlertLevel.critical,
        message: 'Rendimiento crítico detectado. Posible falla en el equipo.',
        timestamp: now.subtract(const Duration(minutes: 18)),
        isRead: false,
        actionRequired: 'Mantenimiento urgente requerido',
      ),
      EfficiencyAlert(
        id: 'alert_3',
        indicatorId: 'area_1',
        indicatorName: 'Área de Producción A',
        level: AlertLevel.warning,
        message: 'Eficiencia ligeramente por debajo del objetivo.',
        timestamp: now.subtract(const Duration(minutes: 15)),
        isRead: false,
        actionRequired: 'Monitorear y optimizar procesos',
      ),
      EfficiencyAlert(
        id: 'alert_4',
        indicatorId: 'machine_2',
        indicatorName: 'Prensa Hidráulica PH-205',
        level: AlertLevel.warning,
        message: 'Rendimiento por debajo del objetivo. Revisar configuración.',
        timestamp: now.subtract(const Duration(minutes: 12)),
        isRead: true,
        actionRequired: 'Calibración de parámetros',
      ),
      EfficiencyAlert(
        id: 'alert_5',
        indicatorId: 'machine_1',
        indicatorName: 'Torno CNC-001',
        level: AlertLevel.good,
        message: 'Excelente rendimiento mantenido durante las últimas 24 horas.',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
    ];
  }

  Future<void> refreshData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simular llamada a API
      await Future.delayed(const Duration(seconds: 1));
      
      _indicators = _generateSampleIndicators();
      _alerts = _generateSampleAlerts();
      
    } catch (e) {
      _error = 'Error al cargar datos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void markAlertAsRead(String alertId) {
    final alertIndex = _alerts.indexWhere((alert) => alert.id == alertId);
    if (alertIndex != -1) {
      _alerts[alertIndex] = _alerts[alertIndex].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAlertsAsRead() {
    _alerts = _alerts.map((alert) => alert.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void dismissAlert(String alertId) {
    _alerts.removeWhere((alert) => alert.id == alertId);
    notifyListeners();
  }

  EfficiencyIndicator? getIndicatorById(String id) {
    try {
      return _indicators.firstWhere((indicator) => indicator.id == id);
    } catch (e) {
      return null;
    }
  }

  List<EfficiencyAlert> getAlertsForIndicator(String indicatorId) {
    return _alerts.where((alert) => alert.indicatorId == indicatorId).toList();
  }

  double get overallEfficiency {
    if (_indicators.isEmpty) return 0.0;
    
    final totalEfficiency = _indicators
        .map((indicator) => indicator.efficiency)
        .reduce((a, b) => a + b);
    
    return totalEfficiency / _indicators.length;
  }

  int get criticalIndicatorsCount {
    return _indicators
        .where((indicator) => indicator.alertLevel == AlertLevel.critical)
        .length;
  }

  int get warningIndicatorsCount {
    return _indicators
        .where((indicator) => indicator.alertLevel == AlertLevel.warning)
        .length;
  }
}