// auth_repository.dart
import 'package:dartz/dartz.dart';

import '../entities/user_entity.dart';
import '../../core/error/failures.dart';

/// Contrato abstracto para el repositorio de autenticación
/// 
/// Define las operaciones de autenticación que deben ser implementadas
/// por cualquier fuente de datos (local, remota, mock).
abstract class AuthRepository {
  /// Inicia sesión con email y contraseña
  /// 
  /// Retorna [UserEntity] si las credenciales son válidas
  /// Retorna [AuthFailure] si las credenciales son incorrectas
  /// Retorna [ConnectionFailure] si hay problemas de conexión
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email, 
    String password
  );

  /// Registra un nuevo usuario con email, contraseña y nombre
  /// 
  /// Retorna [UserEntity] creado
  /// Retorna [AuthFailure] si el email ya está registrado
  /// Retorna [ValidationFailure] si los datos son inválidos
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
    String email, 
    String password, 
    String nombre
  );

  /// Cierra la sesión del usuario actual
  Future<Either<Failure, void>> signOut();

  /// Obtiene el usuario actualmente autenticado
  /// 
  /// Retorna [UserEntity] si hay un usuario autenticado
  /// Retorna null si no hay usuario autenticado
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Envía un email para restablecer la contraseña
  /// 
  /// Retorna [AuthFailure] si el email no está registrado
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Verifica si hay un usuario autenticado
  Future<Either<Failure, bool>> isSignedIn();

  /// Verifica el email con el código de verificación
  /// 
  /// Retorna [UserEntity] actualizado con email verificado
  /// Retorna [AuthFailure] si el código es inválido
  Future<Either<Failure, UserEntity>> verifyEmail(
    String email, 
    String verificationCode
  );

  /// Cambia la contraseña del usuario actual
  /// 
  /// Retorna [AuthFailure] si la contraseña actual es incorrecta
  /// Retorna [ValidationFailure] si la nueva contraseña no cumple los requisitos
  Future<Either<Failure, void>> changePassword(
    String currentPassword, 
    String newPassword
  );

  /// Stream de cambios en el estado de autenticación
  /// 
  /// Emite [UserEntity] cuando el usuario inicia sesión
  /// Emite null cuando el usuario cierra sesión
  Stream<UserEntity?> get authStateChanges;
}