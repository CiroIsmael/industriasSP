// user_entity.dart

/// Entidad de dominio para Usuario
/// 
/// Representa al usuario en el dominio de negocio con sus propiedades esenciales.
/// Es inmutable y contiene sólo lo necesario para la lógica de autenticación y autorización.
class UserEntity {
  final String id;
  final String email;
  final String nombre;
  final String? photoUrl;
  final bool isEmailVerified;
  final DateTime fechaCreacion;
  final DateTime ultimoAcceso;

  UserEntity({
    required this.id,
    required this.email,
    required this.nombre,
    this.photoUrl,
    required this.isEmailVerified,
    required this.fechaCreacion,
    required this.ultimoAcceso,
  });

  /// Crea una copia del usuario con los campos actualizados
  UserEntity copyWith({
    String? id,
    String? email,
    String? nombre,
    String? photoUrl,
    bool? isEmailVerified,
    DateTime? fechaCreacion,
    DateTime? ultimoAcceso,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      photoUrl: photoUrl ?? this.photoUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
    );
  }

  /// Indica si el usuario es válido (tiene email verificado y datos básicos)
  bool get isValid => isEmailVerified && email.isNotEmpty && nombre.isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity &&
        other.id == id &&
        other.email == email;
  }

  @override
  int get hashCode {
    return Object.hash(id, email);
  }

  @override
  String toString() {
    return 'UserEntity(id: $id, email: $email, nombre: $nombre)';
  }
}