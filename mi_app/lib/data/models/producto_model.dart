import '../../domain/entities/producto_entity.dart';

class ProductoModel extends ProductoEntity {
  ProductoModel({
    required super.id,
    required super.nombre,
    required super.descripcion,
    required super.imagen,
    required super.estado,
    required super.fechaCreacion,
    required super.ultimaActualizacion,
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    return ProductoModel(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      imagen: json['imagen'] ?? '',
      estado: json['estado'] ?? '',
      fechaCreacion: json['fechaCreacion'] != null 
          ? DateTime.parse(json['fechaCreacion'] as String)
          : DateTime.now(),
      ultimaActualizacion: json['ultimaActualizacion'] != null 
          ? DateTime.parse(json['ultimaActualizacion'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'imagen': imagen,
      'estado': estado,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'ultimaActualizacion': ultimaActualizacion.toIso8601String(),
    };
  }

  factory ProductoModel.fromEntity(ProductoEntity entity) {
    return ProductoModel(
      id: entity.id,
      nombre: entity.nombre,
      descripcion: entity.descripcion,
      imagen: entity.imagen,
      estado: entity.estado,
      fechaCreacion: entity.fechaCreacion,
      ultimaActualizacion: entity.ultimaActualizacion,
    );
  }

  /// Crea una copia del ProductoModel con los campos actualizados
  @override
  ProductoModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagen,
    String? estado,
    DateTime? fechaCreacion,
    DateTime? ultimaActualizacion,
  }) {
    return ProductoModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimaActualizacion: ultimaActualizacion ?? this.ultimaActualizacion,
    );
  }
}