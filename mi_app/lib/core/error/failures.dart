// failures.dart

/// Clase base abstracta para todos los tipos de fallos en la aplicación.
/// 
/// Proporciona una estructura unificada para el manejo de errores
/// con mensajes descriptivos y funcionalidades adicionales.
abstract class Failure implements Exception {
  final String message;
  final String? code;
  final StackTrace? stackTrace;
  
  Failure(this.message, {this.code, this.stackTrace});
  
  @override
  String toString() {
    return '$runtimeType: $message${code != null ? ' (Código: $code)' : ''}';
  }
  
  /// Método para obtener detalles completos del error
  Map<String, dynamic> toMap() {
    return {
      'type': runtimeType.toString(),
      'message': message,
      'code': code,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
  
  /// Método para crear una copia del fallo con información adicional
  Failure copyWith({String? message, String? code, StackTrace? stackTrace}) {
    return _createFailure(
      message: message ?? this.message,
      code: code ?? this.code,
      stackTrace: stackTrace ?? this.stackTrace,
    );
  }
  
  // Método abstracto para que cada subclase implemente su propia creación
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  });
}

/// Fallo relacionado con operaciones del servidor
class ServerFailure extends Failure {
  ServerFailure({
    String message = 'Error en el servidor',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return ServerFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo relacionado con operaciones de caché local
class CacheFailure extends Failure {
  CacheFailure({
    String message = 'Error en el caché',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return CacheFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo relacionado con problemas de conexión de red
class ConnectionFailure extends Failure {
  ConnectionFailure({
    String message = 'Error de conexión',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return ConnectionFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo relacionado con autenticación y autorización
class AuthFailure extends Failure {
  AuthFailure({
    String message = 'Error de autenticación',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return AuthFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo relacionado con validación de datos
class ValidationFailure extends Failure {
  final Map<String, List<String>>? fieldErrors;
  
  ValidationFailure({
    String message = 'Error de validación',
    String? code,
    StackTrace? stackTrace,
    this.fieldErrors,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return ValidationFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
      fieldErrors: fieldErrors,
    );
  }
  
  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    if (fieldErrors != null) {
      map['field_errors'] = fieldErrors;
    }
    return map;
  }
}

/// Fallo relacionado con operaciones de base de datos
class DatabaseFailure extends Failure {
  DatabaseFailure({
    String message = 'Error de base de datos',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return DatabaseFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo relacionado con operaciones de archivos
class FileFailure extends Failure {
  FileFailure({
    String message = 'Error de archivo',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return FileFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Fallo para errores no esperados o genéricos
class UnexpectedFailure extends Failure {
  UnexpectedFailure({
    String message = 'Error inesperado',
    String? code,
    StackTrace? stackTrace,
  }) : super(message, code: code, stackTrace: stackTrace);
  
  @override
  Failure _createFailure({
    required String message,
    String? code,
    StackTrace? stackTrace,
  }) {
    return UnexpectedFailure(
      message: message,
      code: code,
      stackTrace: stackTrace,
    );
  }
}

/// Extensión para convertir excepciones en Failure
extension FailureExtensions on Exception {
  /// Convierte una excepción genérica en un Failure
  Failure toFailure({String? message}) {
    if (this is Failure) {
      return this as Failure;
    }
    
    final errorMessage = message ?? toString();
    
    // Mapeo de excepciones comunes a tipos de Failure
    if (toString().contains('SocketException') ||
        toString().contains('HttpException') ||
        toString().contains('HandshakeException')) {
      return ConnectionFailure(message: errorMessage);
    }
    
    return UnexpectedFailure(message: errorMessage);
  }
}

/// Utilidades para trabajar con Failure
class FailureUtils {
  /// Verifica si un error es de un tipo específico de Failure
  static bool isType<T extends Failure>(dynamic error) {
    return error is T;
  }
  
  /// Obtiene el mensaje de error de forma segura
  static String getMessage(dynamic error, {String defaultMessage = 'Ha ocurrido un error'}) {
    if (error is Failure) {
      return error.message;
    } else if (error is Exception) {
      return error.toString();
    }
    return defaultMessage;
  }
  
  /// Log de errores (podría integrarse con un servicio de logging)
  static void logError(dynamic error, dynamic stackTrace, {String? context}) {
    // Implementación de logging aquí
    print('ERROR${context != null ? ' en $context' : ''}: $error');
    if (stackTrace != null) {
      print('STACKTRACE: $stackTrace');
    }
  }
}