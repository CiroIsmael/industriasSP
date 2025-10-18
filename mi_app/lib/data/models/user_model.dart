import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.id,
    required super.email,
    required super.nombre,
    super.photoUrl,
    required super.isEmailVerified,
    required super.fechaCreacion,
    required super.ultimoAcceso,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      nombre: json['nombre'],
      photoUrl: json['photoUrl'],
      isEmailVerified: json['isEmailVerified'] ?? false,
      fechaCreacion: json['fechaCreacion'] != null 
          ? DateTime.parse(json['fechaCreacion'])
          : DateTime.now(),
      ultimoAcceso: json['ultimoAcceso'] != null 
          ? DateTime.parse(json['ultimoAcceso'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombre': nombre,
      'photoUrl': photoUrl,
      'isEmailVerified': isEmailVerified,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'ultimoAcceso': ultimoAcceso.toIso8601String(),
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      nombre: entity.nombre,
      photoUrl: entity.photoUrl,
      isEmailVerified: entity.isEmailVerified,
      fechaCreacion: entity.fechaCreacion,
      ultimoAcceso: entity.ultimoAcceso,
    );
  }

  /// Crea una copia del UserModel con los campos actualizados
  @override
  UserModel copyWith({
    String? id,
    String? email,
    String? nombre,
    String? photoUrl,
    bool? isEmailVerified,
    DateTime? fechaCreacion,
    DateTime? ultimoAcceso,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      photoUrl: photoUrl ?? this.photoUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
    );
  }
}