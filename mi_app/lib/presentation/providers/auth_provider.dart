// auth_provider.dart
import 'package:flutter/foundation.dart';

// Clase temporal para desarrollo
class UserEntity {
  final String id;
  final String name;
  final String email;
  
  UserEntity({required this.id, required this.name, required this.email});
}

// Clase temporal para desarrollo
class Failure {
  final String message;
  
  Failure(this.message);
}

/// Estados posibles de autenticación
enum AuthStatus { 
  initial, 
  authenticated, 
  unauthenticated, 
  loading, 
  error 
}

/// Provider para gestionar el estado de autenticación de la aplicación
/// 
/// Maneja el flujo completo de autenticación: login, registro, logout,
/// verificación de estado y recuperación de contraseña.
class AuthProvider extends ChangeNotifier {
  // Versión simplificada para desarrollo
  AuthProvider() : _status = AuthStatus.initial;
  
  // Constructor original comentado para referencia futura
  /*
  AuthProvider({
    required SignInUseCase signInUseCase,
    required SignUpUseCase signUpUseCase,
    required SignOutUseCase signOutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required SendPasswordResetEmailUseCase sendPasswordResetEmailUseCase,
    required IsSignedInUseCase isSignedInUseCase,
    required VerifyEmailUseCase verifyEmailUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
  }) : _signInUseCase = signInUseCase,
       _signUpUseCase = signUpUseCase,
       _signOutUseCase = signOutUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       _sendPasswordResetEmailUseCase = sendPasswordResetEmailUseCase,
       _isSignedInUseCase = isSignedInUseCase,
       _verifyEmailUseCase = verifyEmailUseCase,
       _changePasswordUseCase = changePasswordUseCase,
       _status = AuthStatus.initial;
  */

  AuthStatus _status;
  String? _errorMessage;
  String? _userId;
  UserEntity? _user;
  bool _isEmailVerified = false;
  
  // Getters
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get userId => _userId;
  UserEntity? get user => _user;
  bool get isEmailVerified => _isEmailVerified;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  Failure? get lastFailure => _lastFailure;
  
  // Métodos simplificados para desarrollo
  Future<void> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de autenticación exitosa
      await Future.delayed(const Duration(seconds: 1));
      _status = AuthStatus.authenticated;
      _userId = 'user-123';
      _user = UserEntity(id: 'user-123', name: 'Usuario Demo', email: email);
      _isEmailVerified = true;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> signUp(String email, String password, String name) async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de registro exitoso
      await Future.delayed(const Duration(seconds: 1));
      _status = AuthStatus.authenticated;
      _userId = 'user-123';
      _user = UserEntity(id: 'user-123', name: name, email: email);
      _isEmailVerified = false;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> signOut() async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de cierre de sesión exitoso
      await Future.delayed(const Duration(milliseconds: 500));
      _status = AuthStatus.unauthenticated;
      _userId = null;
      _user = null;
      _isEmailVerified = false;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }
  
  Future<void> checkAuthStatus() async {
     _status = AuthStatus.loading;
     _lastFailure = null;
     notifyListeners();
     
     try {
       // Simulación de verificación de estado
       await Future.delayed(const Duration(milliseconds: 500));
       // Para desarrollo, asumimos que no hay sesión activa
       _status = AuthStatus.unauthenticated;
       _user = null;
       _userId = null;
     } catch (e) {
       _status = AuthStatus.error;
       _errorMessage = e.toString();
       _lastFailure = Failure(e.toString());
     }
     
     notifyListeners();
  }
  Failure? _lastFailure;

  // Getters adicionales
  bool get isLoading => _status == AuthStatus.loading;
  bool get hasError => _status == AuthStatus.error;

  /// Inicializar estado de autenticación al iniciar la app
  Future<void> initialize() async {
    if (_status != AuthStatus.initial) return;
    
    await checkAuthStatus();
  }

  /// Verificar email con código
  Future<void> verifyEmail(String email, String verificationCode) async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de verificación exitosa
      await Future.delayed(const Duration(seconds: 1));
      _status = AuthStatus.authenticated;
      _isEmailVerified = true;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }

  /// Cambiar contraseña
  Future<void> changePassword(String currentPassword, String newPassword) async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de cambio de contraseña exitoso
      await Future.delayed(const Duration(seconds: 1));
      _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }

  /// Enviar email para restablecer contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    _status = AuthStatus.loading;
    _lastFailure = null;
    notifyListeners();
    
    try {
      // Simulación de envío de email exitoso
      await Future.delayed(const Duration(seconds: 1));
      _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
      _errorMessage = null;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      _lastFailure = Failure(e.toString());
    }
    
    notifyListeners();
  }

  /// Limpiar error y restaurar estado previo
  void clearError() {
    _errorMessage = null;
    _lastFailure = null;
    _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Forzar actualización del estado (útil después de cambios externos)
  void refresh() {
    notifyListeners();
  }
}