// auth_mock_datasource.dart
import 'dart:async';
import 'dart:math';

import '../models/user_model.dart';
import '../../core/error/failures.dart';

/// Fuente de datos mock para autenticación
/// 
/// Simula operaciones de autenticación para desarrollo y testing
/// sin necesidad de conectarse a servicios reales.
class AuthMockDataSource {
  // Simulación de base de datos de usuarios
  final Map<String, UserModel> _users = {};
  
  // Usuario actualmente autenticado
  UserModel? _currentUser;
  
  // Controlador de stream para cambios en el estado de autenticación
  final _authStateController = StreamController<UserModel?>.broadcast();
  Stream<UserModel?> get authStateChanges => _authStateController.stream;
  
  // Contador para IDs únicos
  int _userCounter = 1;
  
  // Prefijo para IDs de usuarios mock
  static const String _mockIdPrefix = 'mock_user_';
  
  // Constructor con usuarios de prueba
  AuthMockDataSource() {
    _initializeMockUsers();
  }
  
  /// Inicializa usuarios de prueba para testing
  void _initializeMockUsers() {
    final now = DateTime.now();
    final testUsers = [
      UserModel(
        id: '${_mockIdPrefix}test123',
        email: 'test@example.com',
        nombre: 'Usuario Prueba',
        isEmailVerified: true,
        fechaCreacion: now.subtract(const Duration(days: 30)),
        ultimoAcceso: now.subtract(const Duration(hours: 2)),
      ),
      UserModel(
        id: '${_mockIdPrefix}admin',
        email: 'admin@example.com',
        nombre: 'Administrador',
        isEmailVerified: true,
        fechaCreacion: now.subtract(const Duration(days: 90)),
        ultimoAcceso: now.subtract(const Duration(minutes: 15)),
      ),
    ];
    
    for (final user in testUsers) {
      _users[user.email] = user;
    }
  }
  
  /// Iniciar sesión con email y contraseña
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    // Validaciones de entrada
    if (email.isEmpty || !email.contains('@')) {
      throw ValidationFailure(message: 'El email proporcionado no es válido');
    }
    
    if (password.isEmpty) {
      throw ValidationFailure(message: 'La contraseña no puede estar vacía');
    }
    
    // Simular delay de red con variabilidad realista
    await _simulateNetworkDelay(min: 800, max: 2500);
    
    // Verificar si el usuario existe
    if (!_users.containsKey(email)) {
      throw AuthFailure(message: 'Usuario no encontrado. Verifique sus credenciales');
    }
    
    // Simular verificación de contraseña
    if (password != 'password123') { // Contraseña mock estándar
      throw AuthFailure(message: 'Contraseña incorrecta');
    }
    
    final user = _users[email]!;
    
    // Verificar si el email está verificado
    if (!user.isEmailVerified) {
      throw AuthFailure(message: 'Por favor verifique su email antes de iniciar sesión');
    }
    
    // Establecer usuario actual
    _currentUser = user;
    _authStateController.add(_currentUser);
    
    return user;
  }
  
  /// Registrar nuevo usuario
  Future<UserModel> signUpWithEmailAndPassword(
    String email, 
    String password, 
    String nombre,
  ) async {
    // Validaciones de entrada
    if (email.isEmpty || !email.contains('@')) {
      throw ValidationFailure(message: 'El email proporcionado no es válido');
    }
    
    if (password.length < 6) {
      throw ValidationFailure(message: 'La contraseña debe tener al menos 6 caracteres');
    }
    
    if (nombre.isEmpty) {
      throw ValidationFailure(message: 'El nombre no puede estar vacío');
    }
    
    // Simular delay de red
    await _simulateNetworkDelay(min: 1000, max: 3000);
    
    // Verificar si el usuario ya existe
    if (_users.containsKey(email)) {
      throw AuthFailure(message: 'El email ya está registrado. ¿Quizás quiere iniciar sesión?');
    }
    
    // Crear nuevo usuario
    final now = DateTime.now();
    final newUser = UserModel(
      id: '$_mockIdPrefix${_userCounter++}',
      email: email,
      nombre: nombre.trim(),
      isEmailVerified: false,
      fechaCreacion: now,
      ultimoAcceso: now,
    );
    
    // Guardar usuario
    _users[email] = newUser;
    
    // En producción, aquí se enviaría un email de verificación
    print('Email de verificación enviado a $email');
    
    // No establecer como usuario actual automáticamente
    // El usuario debe verificar su email primero
    
    return newUser;
  }
  
  /// Verificar email de usuario
  Future<UserModel> verifyEmail(String email, String verificationCode) async {
    await _simulateNetworkDelay(min: 500, max: 1500);
    
    if (!_users.containsKey(email)) {
      throw AuthFailure(message: 'Usuario no encontrado');
    }
    
    // Simular código de verificación (en realidad siempre funciona en mock)
    if (verificationCode != '123456') {
      throw AuthFailure(message: 'Código de verificación inválido');
    }
    
    final user = _users[email]!;
    final updatedUser = UserModel(
      id: user.id,
      email: user.email,
      nombre: user.nombre,
      photoUrl: user.photoUrl,
      isEmailVerified: true,
      fechaCreacion: user.fechaCreacion,
      ultimoAcceso: DateTime.now(),
    );
    _users[email] = updatedUser;
    
    // Si es el usuario actual, actualizarlo
    if (_currentUser?.email == email) {
      _currentUser = updatedUser;
      _authStateController.add(_currentUser);
    }
    
    return updatedUser;
  }
  
  /// Cerrar sesión
  Future<void> signOut() async {
    await _simulateNetworkDelay(min: 200, max: 800);
    _currentUser = null;
    _authStateController.add(null);
  }
  
  /// Obtener usuario actual
  Future<UserModel?> getCurrentUser() async {
    await _simulateNetworkDelay(min: 100, max: 400);
    return _currentUser;
  }
  
  /// Enviar email para restablecer contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    if (email.isEmpty || !email.contains('@')) {
      throw ValidationFailure(message: 'El email proporcionado no es válido');
    }
    
    await _simulateNetworkDelay(min: 800, max: 2000);
    
    if (!_users.containsKey(email)) {
      // Por seguridad, no revelar que el email no existe
      print('Email de restablecimiento enviado a $email (si existe)');
      return;
    }
    
    // En un sistema real, aquí se enviaría el email
    print('Email de restablecimiento enviado a $email');
    
    // Simular guardar token de reseteo (no implementado en mock)
  }
  
  /// Cambiar contraseña
  Future<void> changePassword(String currentPassword, String newPassword) async {
    if (_currentUser == null) {
      throw AuthFailure(message: 'No hay usuario autenticado');
    }
    
    if (newPassword.length < 6) {
      throw ValidationFailure(message: 'La nueva contraseña debe tener al menos 6 caracteres');
    }
    
    await _simulateNetworkDelay(min: 800, max: 2000);
    
    // Verificar contraseña actual (mock)
    if (currentPassword != 'password123') {
      throw AuthFailure(message: 'Contraseña actual incorrecta');
    }
    
    print('Contraseña cambiada exitosamente para ${_currentUser!.email}');
  }
  
  /// Verificar si hay un usuario autenticado
  Future<bool> isSignedIn() async {
    await _simulateNetworkDelay(min: 100, max: 300);
    return _currentUser != null;
  }
  
  /// Simular delay de red con variabilidad
  Future<void> _simulateNetworkDelay({int min = 500, int max = 2000}) async {
    final random = Random();
    final delay = min + random.nextInt(max - min);
    await Future.delayed(Duration(milliseconds: delay));
  }
  
  /// Obtener todos los usuarios (solo para testing/debug)
  List<UserModel> getMockUsersForTesting() {
    return _users.values.toList();
  }
  
  /// Limpiar datos mock (útil para testing)
  void clearMockData() {
    _users.clear();
    _currentUser = null;
    _userCounter = 1;
    _initializeMockUsers();
  }
  
  /// Cerrar streams al finalizar
  void dispose() {
    if (!_authStateController.isClosed) {
      _authStateController.close();
    }
  }
}