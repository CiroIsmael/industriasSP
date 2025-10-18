// producto_local_datasource.dart
import 'dart:async';

import '../models/producto_model.dart';
import '../../core/error/failures.dart';

/// Fuente de datos local para productos
/// 
/// Maneja el almacenamiento y recuperación de productos
/// utilizando una simulación de base de datos local.
class ProductoLocalDataSource {
  // Simulación de datos locales con mapa para acceso rápido por ID
  final Map<String, ProductoModel> _productosMap = {};
  
  // Contador para IDs únicos
  int _idCounter = 1;
  
  // Prefijo para IDs de productos
  static const String _productoIdPrefix = 'prod_';
  
  // Constructor con inicialización de datos de prueba
  ProductoLocalDataSource() {
    _initializeMockProductos();
  }
  
  /// Inicializa productos de prueba
  void _initializeMockProductos() {
    final mockProductos = [
      ProductoModel(
        id: '${_productoIdPrefix}1',
        nombre: 'Envitera',
        descripcion: 'En revisión',
        imagen: 'assets/images/imagen.png',
        estado: 'EN REVISIÓN',
        fechaCreacion: DateTime.now().subtract(Duration(days: 2)),
        ultimaActualizacion: DateTime.now().subtract(Duration(hours: 5)),
      ),
      ProductoModel(
        id: '${_productoIdPrefix}2',
        nombre: 'Podrigarador',
        descripcion: '5 movalo',
        imagen: 'assets/images/refrigerador.png',
        estado: 'EN PRODUCCIÓN',
        fechaCreacion: DateTime.now().subtract(Duration(days: 5)),
        ultimaActualizacion: DateTime.now().subtract(Duration(hours: 2)),
      ),
      ProductoModel(
        id: '${_productoIdPrefix}3',
        nombre: 'Fuera de línea',
        descripcion: 'FUERA DE LÍNEA',
        imagen: 'assets/images/lavadero.png',
        estado: '80% en cumplimiento',
        fechaCreacion: DateTime.now().subtract(Duration(days: 7)),
        ultimaActualizacion: DateTime.now().subtract(Duration(days: 1)),
      ),
      ProductoModel(
        id: '${_productoIdPrefix}4',
        nombre: 'Insalamlado',
        descripcion: '6 unidades',
        imagen: 'assets/images/cocina.png',
        estado: 'EN PRODUCCIÓN',
        fechaCreacion: DateTime.now().subtract(Duration(days: 3)),
        ultimaActualizacion: DateTime.now().subtract(Duration(hours: 3)),
      ),
    ];
    
    for (final producto in mockProductos) {
      _productosMap[producto.id] = producto;
    }
  }
  
  /// Obtener todos los productos con opciones de filtrado y ordenamiento
  Future<List<ProductoModel>> getProductos({
    String? estadoFilter,
    String? searchQuery,
    bool sortByDate = false,
  }) async {
    // Simular delay de red con variabilidad
    await _simulateDelay(min: 300, max: 1200);
    
    var productos = _productosMap.values.toList();
    
    // Aplicar filtros si se especifican
    if (estadoFilter != null && estadoFilter.isNotEmpty) {
      productos = productos.where((p) => p.estado == estadoFilter).toList();
    }
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      productos = productos.where((p) =>
        p.nombre.toLowerCase().contains(query) ||
        p.descripcion.toLowerCase().contains(query) ||
        p.estado.toLowerCase().contains(query)
      ).toList();
    }
    
    // Aplicar ordenamiento
    if (sortByDate) {
      productos.sort((a, b) => 
        b.fechaCreacion.compareTo(a.fechaCreacion)
      );
    } else {
      productos.sort((a, b) => a.nombre.compareTo(b.nombre));
    }
    
    return productos;
  }
  
  /// Obtener producto por ID
  Future<ProductoModel> getProductoById(String id) async {
    // Validar ID
    if (id.isEmpty) {
      throw ValidationFailure(message: 'El ID del producto no puede estar vacío');
    }
    
    await _simulateDelay(min: 200, max: 600);
    
    final producto = _productosMap[id];
    if (producto == null) {
      throw CacheFailure(message: 'Producto con ID $id no encontrado');
    }
    
    return producto;
  }
  
  /// Agregar nuevo producto
  Future<ProductoModel> addProducto(ProductoModel producto) async {
    // Validar producto
    _validateProducto(producto);
    
    await _simulateDelay(min: 400, max: 1000);
    
    // Generar ID único si no se proporciona
    final newId = producto.id.isEmpty 
      ? '$_productoIdPrefix${_idCounter++}' 
      : producto.id;
    
    // Crear producto con ID y timestamps
    final newProducto = producto.copyWith(
      id: newId,
      fechaCreacion: DateTime.now(),
      ultimaActualizacion: DateTime.now(),
    );
    
    // Guardar producto
    _productosMap[newProducto.id] = newProducto;
    
    return newProducto;
  }
  
  /// Actualizar producto existente
  Future<ProductoModel> updateProducto(ProductoModel producto) async {
    // Validar producto
    _validateProducto(producto);
    
    if (producto.id.isEmpty) {
      throw ValidationFailure(message: 'El ID del producto es requerido para actualizar');
    }
    
    await _simulateDelay(min: 400, max: 800);
    
    // Verificar existencia
    if (!_productosMap.containsKey(producto.id)) {
      throw CacheFailure(message: 'Producto con ID ${producto.id} no encontrado para actualizar');
    }
    
    // Actualizar con nuevo timestamp
    final updatedProducto = producto.copyWith(
      ultimaActualizacion: DateTime.now(),
    );
    
    _productosMap[producto.id] = updatedProducto;
    
    return updatedProducto;
  }
  
  /// Eliminar producto por ID
  Future<void> deleteProducto(String id) async {
    if (id.isEmpty) {
      throw ValidationFailure(message: 'El ID del producto no puede estar vacío');
    }
    
    await _simulateDelay(min: 300, max: 700);
    
    if (!_productosMap.containsKey(id)) {
      throw CacheFailure(message: 'Producto con ID $id no encontrado para eliminar');
    }
    
    _productosMap.remove(id);
  }
  
  /// Obtener productos por estado
  Future<List<ProductoModel>> getProductosByEstado(String estado) async {
    if (estado.isEmpty) {
      throw ValidationFailure(message: 'El estado no puede estar vacío');
    }
    
    await _simulateDelay(min: 200, max: 500);
    
    return _productosMap.values
        .where((p) => p.estado == estado)
        .toList();
  }
  
  /// Buscar productos por término
  Future<List<ProductoModel>> searchProductos(String query) async {
    if (query.isEmpty) {
      return getProductos();
    }
    
    await _simulateDelay(min: 300, max: 800);
    
    final lowerQuery = query.toLowerCase();
    return _productosMap.values
        .where((p) =>
          p.nombre.toLowerCase().contains(lowerQuery) ||
          p.descripcion.toLowerCase().contains(lowerQuery))
        .toList();
  }
  
  /// Validar datos del producto
  void _validateProducto(ProductoModel producto) {
    if (producto.nombre.isEmpty) {
      throw ValidationFailure(message: 'El nombre del producto no puede estar vacío');
    }
    
    if (producto.descripcion.isEmpty) {
      throw ValidationFailure(message: 'La descripción del producto no puede estar vacía');
    }
    
    if (producto.estado.isEmpty) {
      throw ValidationFailure(message: 'El estado del producto no puede estar vacío');
    }
  }
  
  /// Simular delay con variabilidad
  Future<void> _simulateDelay({int min = 200, int max = 1000}) async {
    final delay = Duration(milliseconds: min + (DateTime.now().microsecond % (max - min)));
    await Future.delayed(delay);
  }
  
  /// Obtener estadísticas de productos
  Future<Map<String, int>> getProductStats() async {
    await _simulateDelay(min: 400, max: 800);
    
    final stats = <String, int>{};
    for (final producto in _productosMap.values) {
      stats[producto.estado] = (stats[producto.estado] ?? 0) + 1;
    }
    
    return stats;
  }
  
  /// Limpiar todos los datos (útil para testing)
  Future<void> clearAll() async {
    await _simulateDelay(min: 100, max: 300);
    _productosMap.clear();
    _idCounter = 1;
    _initializeMockProductos();
  }
  
  /// Obtener número total de productos
  Future<int> get count async {
    await _simulateDelay(min: 100, max: 200);
    return _productosMap.length;
  }
}