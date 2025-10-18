import 'package:flutter/foundation.dart';
import '../models/kpi_model.dart';
import '../models/producto.dart';

class KpiProvider extends ChangeNotifier {
  KpiDashboard? _dashboard;
  KpiPeriod _selectedPeriod = KpiPeriod.month;
  bool _isLoading = false;
  String? _error;

  // Getters
  KpiDashboard? get dashboard => _dashboard;
  KpiPeriod get selectedPeriod => _selectedPeriod;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Datos simulados para demostración
  final List<Producto> _productos = [
    Producto(
      id: '1',
      nombre: 'Cocina Industrial',
      descripcion: 'Cocina de acero inoxidable',
      imagen: 'assets/images/cocina.png',
      estado: 'COMPLETADO',
      precio: 10000.0, // S/ 2500.0 * 4.00 (tipo de cambio USD a PEN)
      stock: 15,
      fechaCreacion: DateTime.now().subtract(const Duration(days: 30)),
      ultimaActualizacion: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Producto(
      id: '2',
      nombre: 'Refrigerador Comercial',
      descripcion: 'Refrigerador de gran capacidad',
      imagen: 'assets/images/refrigerador.png',
      estado: 'EN PRODUCCIÓN',
      precio: 12800.0, // S/ 3200.0 * 4.00 (tipo de cambio USD a PEN)
      stock: 8,
      fechaCreacion: DateTime.now().subtract(const Duration(days: 25)),
      ultimaActualizacion: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Producto(
      id: '3',
      nombre: 'Lavadero Industrial',
      descripcion: 'Sistema de lavado profesional',
      imagen: 'assets/images/lavadero.png',
      estado: 'PENDIENTE',
      precio: 7200.0, // S/ 1800.0 * 4.00 (tipo de cambio USD a PEN)
      stock: 12,
      fechaCreacion: DateTime.now().subtract(const Duration(days: 20)),
      ultimaActualizacion: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  /// Inicializa el provider
  Future<void> initialize() async {
    await initializeDashboard();
  }

  /// Inicializa el dashboard con datos
  Future<void> initializeDashboard() async {
    _setLoading(true);
    try {
      await _calculateKpis();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar KPIs: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Cambia el período seleccionado y recalcula KPIs
  Future<void> changePeriod(KpiPeriod period) async {
    if (_selectedPeriod == period) return;
    
    _selectedPeriod = period;
    notifyListeners();
    
    await _calculateKpis();
  }

  /// Actualiza los KPIs
  Future<void> refreshKpis() async {
    await _calculateKpis();
  }

  /// Calcula todas las métricas KPI
  Future<void> _calculateKpis() async {
    final now = DateTime.now();
    final startDate = _getStartDateForPeriod(now, _selectedPeriod);
    
    // Simular delay de carga
    await Future.delayed(const Duration(milliseconds: 500));
    
    final metrics = <KpiMetric>[
      // Métricas de productos
      _calculateProductMetrics(),
      _calculateStockMetrics(),
      _calculateInventoryValue(),
      
      // Métricas de pedidos (simuladas)
      _calculateOrderMetrics(),
      _calculateCompletedOrders(),
      _calculatePendingOrders(),
      
      // Métricas de productividad
      _calculateProductivityMetrics(),
      _calculateEfficiencyMetrics(),
    ];
    
    final chartData = _generateChartData(startDate, now);
    
    _dashboard = KpiDashboard(
      metrics: metrics,
      chartData: chartData,
      lastUpdated: now,
      period: _selectedPeriod,
    );
    
    notifyListeners();
  }

  /// Calcula métricas de productos
  KpiMetric _calculateProductMetrics() {
    final totalProducts = _productos.length.toDouble();
    final previousValue = totalProducts - 1; // Simulado
    
    return KpiMetric(
      id: 'products_total',
      title: 'Total Productos',
      value: totalProducts,
      previousValue: previousValue,
      unit: 'productos',
      type: KpiType.integer,
      lastUpdated: DateTime.now(),
      isPositiveTrend: totalProducts > previousValue,
      description: 'Número total de productos en catálogo',
    );
  }

  /// Calcula métricas de stock
  KpiMetric _calculateStockMetrics() {
    final totalStock = _productos.fold<double>(
      0, (sum, producto) => sum + producto.stock,
    );
    // Simular stock bajo para activar alertas
    final adjustedStock = totalStock * 0.3; // Reducir stock para demo
    final previousStock = adjustedStock + 2; // Simulado
    
    return KpiMetric(
      id: 'stock_total',
      title: 'Stock Total',
      value: adjustedStock,
      previousValue: previousStock,
      unit: 'unidades',
      type: KpiType.integer,
      lastUpdated: DateTime.now(),
      isPositiveTrend: adjustedStock > previousStock,
      description: 'Inventario total disponible',
    );
  }

  /// Calcula valor del inventario
  KpiMetric _calculateInventoryValue() {
    final totalValue = _productos.fold<double>(
      0, (sum, producto) => sum + (producto.precio * producto.stock),
    );
    final previousValue = totalValue * 0.95; // Simulado
    
    return KpiMetric(
      id: 'inventory_value',
      title: 'Valor Inventario',
      value: totalValue,
      previousValue: previousValue,
      unit: 'S/',
      type: KpiType.currency,
      lastUpdated: DateTime.now(),
      isPositiveTrend: totalValue > previousValue,
      description: 'Valor total del inventario',
    );
  }

  /// Calcula métricas de pedidos (simuladas)
  KpiMetric _calculateOrderMetrics() {
    final totalOrders = 45.0; // Simulado
    final previousOrders = 38.0; // Simulado
    
    return KpiMetric(
      id: 'orders_total',
      title: 'Total Pedidos',
      value: totalOrders,
      previousValue: previousOrders,
      unit: 'pedidos',
      type: KpiType.integer,
      lastUpdated: DateTime.now(),
      isPositiveTrend: totalOrders > previousOrders,
      description: 'Número total de pedidos procesados',
    );
  }

  /// Calcula pedidos completados
  KpiMetric _calculateCompletedOrders() {
    final completedOrders = 38.0; // Simulado
    final previousCompleted = 32.0; // Simulado
    
    return KpiMetric(
      id: 'orders_completed',
      title: 'Pedidos Completados',
      value: completedOrders,
      previousValue: previousCompleted,
      unit: 'pedidos',
      type: KpiType.integer,
      lastUpdated: DateTime.now(),
      isPositiveTrend: completedOrders > previousCompleted,
      description: 'Pedidos finalizados exitosamente',
    );
  }

  /// Calcula pedidos pendientes
  KpiMetric _calculatePendingOrders() {
    final pendingOrders = 7.0; // Simulado
    final previousPending = 6.0; // Simulado
    
    return KpiMetric(
      id: 'orders_pending',
      title: 'Pedidos Pendientes',
      value: pendingOrders,
      previousValue: previousPending,
      unit: 'pedidos',
      type: KpiType.integer,
      lastUpdated: DateTime.now(),
      isPositiveTrend: pendingOrders < previousPending,
      description: 'Pedidos en proceso o pendientes',
    );
  }

  /// Calcula métricas de productividad
  KpiMetric _calculateProductivityMetrics() {
    // Simular productividad baja para activar alertas
    final productivity = 68.5; // Reducido para demo
    final previousProductivity = 72.3; // Simulado
    
    return KpiMetric(
      id: 'productivity_overall',
      title: 'Productividad General',
      value: productivity,
      previousValue: previousProductivity,
      unit: '%',
      type: KpiType.percentage,
      lastUpdated: DateTime.now(),
      isPositiveTrend: productivity > previousProductivity,
      description: 'Índice general de productividad',
    );
  }

  /// Calcula métricas de eficiencia
  KpiMetric _calculateEfficiencyMetrics() {
    final efficiency = 92.1; // Simulado
    final previousEfficiency = 89.7; // Simulado
    
    return KpiMetric(
      id: 'efficiency_overall',
      title: 'Eficiencia Operacional',
      value: efficiency,
      previousValue: previousEfficiency,
      unit: '%',
      type: KpiType.percentage,
      lastUpdated: DateTime.now(),
      isPositiveTrend: efficiency > previousEfficiency,
      description: 'Eficiencia en procesos operacionales',
    );
  }

  /// Genera datos para gráficos
  List<ChartData> _generateChartData(DateTime startDate, DateTime endDate) {
    final data = <ChartData>[];
    final days = endDate.difference(startDate).inDays;
    
    for (int i = 0; i <= days; i++) {
      final date = startDate.add(Duration(days: i));
      final baseValue = 75.0;
      final variation = (i * 2.5) + (i % 3 * 5) - (i % 7 * 3);
      final value = baseValue + variation;
      
      data.add(ChartData(
        label: 'Día ${i + 1}',
        value: value.clamp(60.0, 100.0),
        date: date,
        category: 'productivity',
      ));
    }
    
    return data;
  }

  /// Obtiene la fecha de inicio según el período
  DateTime _getStartDateForPeriod(DateTime endDate, KpiPeriod period) {
    switch (period) {
      case KpiPeriod.day:
        return DateTime(endDate.year, endDate.month, endDate.day);
      case KpiPeriod.week:
        return endDate.subtract(Duration(days: endDate.weekday - 1));
      case KpiPeriod.month:
        return DateTime(endDate.year, endDate.month, 1);
      case KpiPeriod.quarter:
        final quarterStart = ((endDate.month - 1) ~/ 3) * 3 + 1;
        return DateTime(endDate.year, quarterStart, 1);
      case KpiPeriod.year:
        return DateTime(endDate.year, 1, 1);
    }
  }

  /// Establece el estado de carga
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Obtiene métricas críticas (con alertas)
  List<KpiMetric> getCriticalMetrics() {
    if (_dashboard == null) return [];
    
    return _dashboard!.metrics.where((metric) {
      // Definir criterios para métricas críticas
      switch (metric.id) {
        case 'stock_total':
          return metric.value < 20; // Stock bajo
        case 'orders_pending':
          return metric.value > 10; // Muchos pedidos pendientes
        case 'productivity_overall':
          return metric.value < 80; // Productividad baja
        case 'efficiency_overall':
          return metric.value < 85; // Eficiencia baja
        default:
          return false;
      }
    }).toList();
  }

  /// Exporta datos de KPIs (simulado)
  Future<String> exportKpiData() async {
    if (_dashboard == null) return '';
    
    final buffer = StringBuffer();
    buffer.writeln('Reporte de KPIs - ${_dashboard!.lastUpdated}');
    buffer.writeln('Período: ${_selectedPeriod.displayName}');
    buffer.writeln('=' * 50);
    
    for (final metric in _dashboard!.metrics) {
      buffer.writeln('${metric.title}: ${metric.formattedValue}');
      if (metric.formattedChange != null) {
        buffer.writeln('  Cambio: ${metric.formattedChange}');
      }
      buffer.writeln('  Descripción: ${metric.description}');
      buffer.writeln('');
    }
    
    return buffer.toString();
  }
}