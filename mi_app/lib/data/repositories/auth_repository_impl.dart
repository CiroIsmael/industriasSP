import 'package:dartz/dartz.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/error/failures.dart';
import '../datasources/auth_mock_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthMockDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(String email, String password) async {
    try {
      final userModel = await dataSource.signInWithEmailAndPassword(email, password);
      return Right(userModel);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al iniciar sesión: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(String email, String password, String nombre) async {
    try {
      final userModel = await dataSource.signUpWithEmailAndPassword(email, password, nombre);
      return Right(userModel);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al registrar usuario: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await dataSource.signOut();
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al cerrar sesión: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final user = await dataSource.getCurrentUser();
      return Right(user);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al obtener usuario actual: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await dataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al enviar email de restablecimiento: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isSignedIn() async {
    try {
      final isSignedIn = await dataSource.isSignedIn();
      return Right(isSignedIn);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al verificar estado de autenticación: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyEmail(String email, String verificationCode) async {
    try {
      final userModel = await dataSource.verifyEmail(email, verificationCode);
      return Right(userModel);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al verificar email: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword(String currentPassword, String newPassword) async {
    try {
      await dataSource.changePassword(currentPassword, newPassword);
      return const Right(null);
    } catch (e) {
      if (e is Failure) {
        return Left(e);
      }
      return Left(UnexpectedFailure(message: 'Error al cambiar contraseña: $e'));
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges => dataSource.authStateChanges;
}