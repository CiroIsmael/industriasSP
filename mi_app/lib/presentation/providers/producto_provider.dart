// producto_provider.dart
import 'package:flutter/foundation.dart';
import '../../domain/entities/producto_entity.dart';

// Reutilizamos la clase Failure del auth_provider.dart
class Failure {
  final String message;
  
  Failure(this.message);
}

/// Estados de carga para productos
enum ProductosStatus { 
  initial, 
  loading, 
  loaded, 
  error,
  updating,
  adding,
  deleting 
}

/// Provider para gestionar el estado de los productos
/// 
/// Maneja las operaciones CRUD de productos y mantiene el estado
/// sincronizado con la capa de datos.
class ProductoProvider extends ChangeNotifier {
  // Versión simplificada para desarrollo
  ProductoProvider() : _status = ProductosStatus.initial {
    // Inicializar con datos de ejemplo
    _cargarProductosEjemplo();
  }
  
  // Constructor original comentado para referencia futura
  /*
  ProductoProvider({
    required GetProductosUseCase getProductosUseCase,
    required GetProductoByIdUseCase getProductoByIdUseCase,
    required AddProductoUseCase addProductoUseCase,
    required UpdateProductoUseCase updateProductoUseCase,
    required DeleteProductoUseCase deleteProductoUseCase,
  }) : _getProductosUseCase = getProductosUseCase,
       _getProductoByIdUseCase = getProductoByIdUseCase,
       _addProductoUseCase = addProductoUseCase,
       _updateProductoUseCase = updateProductoUseCase,
       _deleteProductoUseCase = deleteProductoUseCase,
       _status = ProductosStatus.initial;
  */

  List<ProductoEntity> _productos = [];
  ProductoEntity? _selectedProducto;
  ProductosStatus _status;
  Failure? _lastFailure;
  
  // Getters
  List<ProductoEntity> get productos => _productos;
  ProductoEntity? get selectedProducto => _selectedProducto;
  ProductosStatus get status => _status;
  Failure? get lastFailure => _lastFailure;
  
  // Métodos simplificados para desarrollo
  void _cargarProductosEjemplo() {
    final now = DateTime.now();
    _productos = [
      ProductoEntity(
        id: '1',
        nombre: 'Producto 1',
        descripcion: 'Descripción del producto 1',
        imagen: 'assets/images/producto1.jpg',
        estado: 'DISPONIBLE',
        fechaCreacion: now,
        ultimaActualizacion: now,
      ),
      ProductoEntity(
        id: '2',
        nombre: 'Producto 2',
        descripcion: 'Descripción del producto 2',
        imagen: 'assets/images/producto2.jpg',
        estado: 'PRODUCCIÓN',
        fechaCreacion: now,
        ultimaActualizacion: now,
      ),
      ProductoEntity(
        id: '3',
        nombre: 'Producto 3',
        descripcion: 'Descripción del producto 3',
        imagen: 'assets/images/producto3.jpg',
        estado: 'REVISIÓN',
        fechaCreacion: now,
        ultimaActualizacion: now,
      ),
    ];
  }
  
  Future<void> getProductos() async {
    _status = ProductosStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de carga de datos
      await Future.delayed(const Duration(seconds: 1));
      // Ya tenemos los productos cargados en _cargarProductosEjemplo
      _status = ProductosStatus.loaded;
    } catch (e) {
      _status = ProductosStatus.error;
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> getProductoById(String id) async {
    _status = ProductosStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de carga de datos
      await Future.delayed(const Duration(milliseconds: 500));
      _selectedProducto = _productos.firstWhere(
        (producto) => producto.id == id,
        orElse: () => throw Exception('Producto no encontrado'),
      );
      _status = ProductosStatus.loaded;
    } catch (e) {
      _status = ProductosStatus.error;
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> addProducto(ProductoEntity producto) async {
    _status = ProductosStatus.adding;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de agregar producto
      await Future.delayed(const Duration(seconds: 1));
      _productos.add(producto);
      _status = ProductosStatus.loaded;
    } catch (e) {
      _status = ProductosStatus.error;
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> updateProducto(ProductoEntity producto) async {
    _status = ProductosStatus.updating;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de actualizar producto
      await Future.delayed(const Duration(seconds: 1));
      final index = _productos.indexWhere((p) => p.id == producto.id);
      if (index != -1) {
        _productos[index] = producto;
        if (_selectedProducto?.id == producto.id) {
          _selectedProducto = producto;
        }
      } else {
        throw Exception('Producto no encontrado');
      }
      _status = ProductosStatus.loaded;
    } catch (e) {
      _status = ProductosStatus.error;
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> deleteProducto(String id) async {
    _status = ProductosStatus.deleting;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de eliminar producto
      await Future.delayed(const Duration(seconds: 1));
      _productos.removeWhere((producto) => producto.id == id);
      if (_selectedProducto?.id == id) {
        _selectedProducto = null;
      }
      _status = ProductosStatus.loaded;
    } catch (e) {
      _status = ProductosStatus.error;
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }

  // Getters adicionales
  bool get isLoading => _status == ProductosStatus.loading;
  bool get hasError => _status == ProductosStatus.error;
  int get totalProductos => _productos.length;





  /// Seleccionar producto (sin cargar desde la base de datos)
  void selectProducto(ProductoEntity? producto) {
    _selectedProducto = producto;
    notifyListeners();
  }

  /// Limpiar producto seleccionado
  void clearSelectedProducto() {
    _selectedProducto = null;
    notifyListeners();
  }

  /// Buscar productos por término
  List<ProductoEntity> searchProductos(String query) {
    if (query.isEmpty) return _productos;
    
    final lowerQuery = query.toLowerCase();
    return _productos.where((p) =>
      p.nombre.toLowerCase().contains(lowerQuery) ||
      p.descripcion.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  /// Limpiar todos los errores
  void clearError() {
    _lastFailure = null;
    _status = _productos.isEmpty ? ProductosStatus.initial : ProductosStatus.loaded;
    notifyListeners();
  }

  /// Limpiar todos los productos (usado cuando se cierra sesión)
  void clearProductos() {
    _productos.clear();
    _selectedProducto = null;
    _status = ProductosStatus.initial;
    _lastFailure = null;
    notifyListeners();
  }

  /// Forzar actualización del estado
  void refresh() {
    notifyListeners();
  }
}