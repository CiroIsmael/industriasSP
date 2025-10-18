// auth_usecases.dart
import 'package:dartz/dartz.dart';

import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para iniciar sesión
class SignInUseCase {
  final AuthRepository _repository;

  SignInUseCase(this._repository);

  /// Ejecuta el inicio de sesión con email y contraseña
  Future<Either<Failure, UserEntity>> execute(String email, String password) async {
    try {
      // Validaciones básicas
      if (email.isEmpty || !email.contains('@')) {
        return Left(ValidationFailure(message: 'El email proporcionado no es válido'));
      }

      if (password.isEmpty) {
        return Left(ValidationFailure(message: 'La contraseña no puede estar vacía'));
      }

      return await _repository.signInWithEmailAndPassword(email, password);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al iniciar sesión: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para registrar nuevo usuario
class SignUpUseCase {
  final AuthRepository _repository;

  SignUpUseCase(this._repository);

  /// Ejecuta el registro de nuevo usuario
  Future<Either<Failure, UserEntity>> execute(
    String email, 
    String password, 
    String nombre
  ) async {
    try {
      // Validaciones
      if (email.isEmpty || !email.contains('@')) {
        return Left(ValidationFailure(message: 'El email proporcionado no es válido'));
      }

      if (password.length < 6) {
        return Left(ValidationFailure(message: 'La contraseña debe tener al menos 6 caracteres'));
      }

      if (nombre.isEmpty) {
        return Left(ValidationFailure(message: 'El nombre no puede estar vacío'));
      }

      return await _repository.signUpWithEmailAndPassword(email, password, nombre);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al registrar usuario: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para cerrar sesión
class SignOutUseCase {
  final AuthRepository _repository;

  SignOutUseCase(this._repository);

  /// Ejecuta el cierre de sesión
  Future<Either<Failure, void>> execute() async {
    try {
      return await _repository.signOut();
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al cerrar sesión: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para obtener usuario actual
class GetCurrentUserUseCase {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  /// Obtiene el usuario actualmente autenticado
  Future<Either<Failure, UserEntity?>> execute() async {
    try {
      return await _repository.getCurrentUser();
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al obtener usuario actual: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para enviar email de restablecimiento
class SendPasswordResetEmailUseCase {
  final AuthRepository _repository;

  SendPasswordResetEmailUseCase(this._repository);

  /// Envía email para restablecer contraseña
  Future<Either<Failure, void>> execute(String email) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        return Left(ValidationFailure(message: 'El email proporcionado no es válido'));
      }

      return await _repository.sendPasswordResetEmail(email);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al enviar email de restablecimiento: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para verificar estado de autenticación
class IsSignedInUseCase {
  final AuthRepository _repository;

  IsSignedInUseCase(this._repository);

  /// Verifica si hay un usuario autenticado
  Future<Either<Failure, bool>> execute() async {
    try {
      return await _repository.isSignedIn();
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al verificar autenticación: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para verificar email
class VerifyEmailUseCase {
  final AuthRepository _repository;

  VerifyEmailUseCase(this._repository);

  /// Verifica el email con código de verificación
  Future<Either<Failure, UserEntity>> execute(String email, String verificationCode) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        return Left(ValidationFailure(message: 'El email proporcionado no es válido'));
      }

      if (verificationCode.isEmpty) {
        return Left(ValidationFailure(message: 'El código de verificación no puede estar vacío'));
      }

      return await _repository.verifyEmail(email, verificationCode);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al verificar email: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}

/// Caso de uso para cambiar contraseña
class ChangePasswordUseCase {
  final AuthRepository _repository;

  ChangePasswordUseCase(this._repository);

  /// Cambia la contraseña del usuario actual
  Future<Either<Failure, void>> execute(String currentPassword, String newPassword) async {
    try {
      if (currentPassword.isEmpty) {
        return Left(ValidationFailure(message: 'La contraseña actual no puede estar vacía'));
      }

      if (newPassword.length < 6) {
        return Left(ValidationFailure(message: 'La nueva contraseña debe tener al menos 6 caracteres'));
      }

      return await _repository.changePassword(currentPassword, newPassword);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al cambiar contraseña: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}