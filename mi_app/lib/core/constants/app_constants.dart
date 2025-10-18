// app_constants.dart
/// Constantes globales de la aplicación
/// 
/// Este archivo centraliza todas las constantes utilizadas en la aplicación
/// para facilitar su mantenimiento y consistencia.
class AppConstants {
  // API URLs
  static const String baseUrl = 'https://api.example.com';
  static const String apiVersion = '/v1';
  static const int apiTimeout = 30000; // milisegundos
  
  // Endpoints específicos
  static const String loginEndpoint = '/auth/login';
  static const String registroEndpoint = '/auth/register';
  static const String pedidosEndpoint = '/pedidos';
  static const String usuariosEndpoint = '/usuarios';

  // Rutas de navegación
  static const String splashRoute = '/splash';
  static const String loginRoute = '/login';
  static const String registroRoute = '/registro';
  static const String homeRoute = '/';
  static const String nuevoPedidoRoute = '/nuevo_pedido';
  static const String detallePedidoRoute = '/detalle_pedido';
  static const String panelControlRoute = '/panel_control';
  static const String perfilRoute = '/perfil';
  static const String configuracionRoute = '/configuracion';
  
  // Preferencias de almacenamiento
  static const String prefThemeMode = 'theme_mode';
  static const String prefIsLoggedIn = 'is_logged_in';
  static const String prefUserToken = 'user_token';
  static const String prefUserId = 'user_id';
  static const String prefUserName = 'user_name';
  static const String prefUserEmail = 'user_email';
  static const String prefRememberMe = 'remember_me';
  static const String prefLanguage = 'app_language';
  
  // Tiempos y duraciones
  static const int splashDuration = 2; // segundos
  static const int sessionTimeout = 30; // minutos
  static const int connectionTimeout = 15; // segundos
  static const int receiveTimeout = 20; // segundos
  static const int debounceTime = 500; // milisegundos para evitar múltiples taps
  
  // Validación
  static const int passwordMinLength = 6;
  static const int passwordMaxLength = 20;
  static const int nameMinLength = 2;
  static const int nameMaxLength = 50;
  static const int phoneMinLength = 8;
  static const int phoneMaxLength = 15;
  static const String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phoneRegex = r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$';
  
  // Tamaños y dimensiones
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double buttonHeight = 50.0;
  static const double iconSize = 24.0;
  static const double appBarHeight = 56.0;
  
  // Mensajes de error
  static const String connectionError = 'Error de conexión. Verifica tu internet.';
  static const String serverError = 'Error del servidor. Intenta nuevamente.';
  static const String unexpectedError = 'Error inesperado. Contacta al soporte.';
  static const String invalidCredentials = 'Credenciales incorrectas.';
  static const String requiredField = 'Este campo es obligatorio.';
  
  // Estados de la aplicación
  static const String statusPending = 'pendiente';
  static const String statusInProgress = 'en_progreso';
  static const String statusCompleted = 'completado';
  static const String statusCancelled = 'cancelado';
  
  // Formatos de fecha y hora
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  
  // Límites de datos
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int itemsPerPage = 20;
}