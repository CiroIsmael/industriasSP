// producto_entity.dart

/// Entidad de dominio para Producto
/// 
/// Representa el concepto central de producto en el dominio de negocio.
/// Es inmutable y contiene sólo las propiedades esenciales para la lógica de negocio.
class ProductoEntity {
  final String id;
  final String nombre;
  final String descripcion;
  final String imagen;
  final String estado;
  final DateTime fechaCreacion;
  final DateTime ultimaActualizacion;

  ProductoEntity({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagen,
    required this.estado,
    required this.fechaCreacion,
    required this.ultimaActualizacion,
  });

  /// Crea una copia del producto con los campos actualizados
  ProductoEntity copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagen,
    String? estado,
    DateTime? fechaCreacion,
    DateTime? ultimaActualizacion,
  }) {
    return ProductoEntity(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimaActualizacion: ultimaActualizacion ?? this.ultimaActualizacion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductoEntity &&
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
    return 'ProductoEntity(id: $id, nombre: $nombre, estado: $estado)';
  }
}