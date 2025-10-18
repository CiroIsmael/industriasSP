// producto.dart

/// Modelo de datos para Producto
/// 
/// Representa un producto en la capa de datos de la aplicación.
/// Incluye propiedades esenciales y métodos de utilidad para
/// manipulación y conversión de datos.
class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final String imagen;
  final String estado;
  final double precio;
  final int stock;
  final DateTime fechaCreacion;
  final DateTime ultimaActualizacion;

  /// Constructor para crear una instancia de Producto
  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagen,
    required this.estado,
    required this.precio,
    required this.stock,
    required this.fechaCreacion,
    required this.ultimaActualizacion,
  });

  /// Constructor para crear un Producto desde un mapa (útil para Firebase, JSON, etc.)
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as String? ?? '',
      nombre: map['nombre'] as String? ?? '',
      descripcion: map['descripcion'] as String? ?? '',
      imagen: map['imagen'] as String? ?? '',
      estado: map['estado'] as String? ?? '',
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0,
      stock: map['stock'] as int? ?? 0,
      fechaCreacion: map['fechaCreacion'] != null 
          ? DateTime.parse(map['fechaCreacion'] as String)
          : DateTime.now(),
      ultimaActualizacion: map['ultimaActualizacion'] != null 
          ? DateTime.parse(map['ultimaActualizacion'] as String)
          : DateTime.now(),
    );
  }

  /// Convierte el Producto a un mapa (útil para Firebase, JSON, etc.)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'imagen': imagen,
      'estado': estado,
      'precio': precio,
      'stock': stock,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'ultimaActualizacion': ultimaActualizacion.toIso8601String(),
    };
  }

  /// Crea una copia del producto con los campos actualizados
  Producto copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagen,
    String? estado,
    double? precio,
    int? stock,
    DateTime? fechaCreacion,
    DateTime? ultimaActualizacion,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      estado: estado ?? this.estado,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimaActualizacion: ultimaActualizacion ?? this.ultimaActualizacion,
    );
  }

  /// Crea un nuevo producto con datos por defecto
  factory Producto.empty() {
    return Producto(
      id: '',
      nombre: '',
      descripcion: '',
      imagen: '',
      estado: 'PENDIENTE',
      precio: 0.0,
      stock: 0,
      fechaCreacion: DateTime.now(),
      ultimaActualizacion: DateTime.now(),
    );
  }

  /// Verifica si el producto está vacío (recién creado)
  bool get isEmpty => id.isEmpty;

  /// Verifica si el producto no está vacío
  bool get isNotEmpty => id.isNotEmpty;

  /// Verifica si el producto es válido (tiene datos mínimos requeridos)
  bool get isValid => nombre.isNotEmpty && estado.isNotEmpty;

  /// Obtiene el estado como valor enumerable (útil para UI)
  ProductoEstado get estadoEnumerado {
    switch (estado.toUpperCase()) {
      case 'EN REVISIÓN':
        return ProductoEstado.enRevision;
      case 'EN PRODUCCIÓN':
        return ProductoEstado.enProduccion;
      case 'COMPLETADO':
        return ProductoEstado.completado;
      case 'CANCELADO':
        return ProductoEstado.cancelado;
      case 'PENDIENTE':
        return ProductoEstado.pendiente;
      default:
        return ProductoEstado.pendiente;
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Producto &&
        other.id == id &&
        other.nombre == nombre &&
        other.descripcion == descripcion &&
        other.imagen == imagen &&
        other.estado == estado;
  }

  @override
  int get hashCode {
    return Object.hash(id, nombre, descripcion, imagen, estado);
  }

  @override
  String toString() {
    return 'Producto(id: $id, nombre: $nombre, estado: $estado)';
  }
}

/// Enumeración para los estados posibles de un producto
enum ProductoEstado {
  pendiente,
  enRevision,
  enProduccion,
  completado,
  cancelado,
}

/// Extensión para utilidades de ProductoEstado
extension ProductoEstadoExtension on ProductoEstado {
  /// Convierte el estado enumerado a string para almacenamiento
  String get tostring {
    switch (this) {
      case ProductoEstado.enRevision:
        return 'EN REVISIÓN';
      case ProductoEstado.enProduccion:
        return 'EN PRODUCCIÓN';
      case ProductoEstado.completado:
        return 'COMPLETADO';
      case ProductoEstado.cancelado:
        return 'CANCELADO';
      case ProductoEstado.pendiente:
        return 'PENDIENTE';
    }
  }

  /// Obtiene un color representativo para el estado (útil para UI)
  String get colorHex {
    switch (this) {
      case ProductoEstado.enRevision:
        return '#FFA500'; // Naranja
      case ProductoEstado.enProduccion:
        return '#2196F3'; // Azul
      case ProductoEstado.completado:
        return '#4CAF50'; // Verde
      case ProductoEstado.cancelado:
        return '#F44336'; // Rojo
      case ProductoEstado.pendiente:
        return '#9E9E9E'; // Gris
    }
  }

  /// Obtiene un icono representativo para el estado (útil para UI)
  String get iconName {
    switch (this) {
      case ProductoEstado.enRevision:
        return 'review';
      case ProductoEstado.enProduccion:
        return 'production';
      case ProductoEstado.completado:
        return 'completed';
      case ProductoEstado.cancelado:
        return 'canceled';
      case ProductoEstado.pendiente:
        return 'pending';
    }
  }
}