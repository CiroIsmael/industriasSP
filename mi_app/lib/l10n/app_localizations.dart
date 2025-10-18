import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const _localizedValues = {
    'es': {
      'pedidoTitle': 'Pedido',
      'volverTooltip': 'Volver',
      'editarPedido': 'Editar Pedido',
      'estadoPedido': 'Estado del Pedido',
      'detallesPedido': 'Detalles del Pedido',
      'cliente': 'Cliente',
      'fecha': 'Fecha',
      'total': 'Total',
      'productos': 'Productos',
      'cantidad': 'Cantidad',
      'precio': 'Precio',
      'subtotal': 'Subtotal',
      'historialCambios': 'Historial de Cambios',
      'imprimirPedido': 'Imprimir Pedido',
      'cancelarPedido': 'Cancelar Pedido',
      'completarPedido': 'Completar Pedido',
      'confirmarCancelacion': '¿Estás seguro de que deseas cancelar este pedido?',
      'confirmarCompletar': '¿Estás seguro de que deseas marcar este pedido como completado?',
      'si': 'Sí',
      'no': 'No',
      'cargando': 'Cargando...',
      'error': 'Error al cargar el pedido',
      'reintentar': 'Reintentar',
      'ingresaCorreo': 'Ingresa tu correo electrónico',
      'correoInvalido': 'Correo electrónico inválido',
      'ingresaContrasena': 'Ingresa tu contraseña',
      'contrasenaCorta': 'La contraseña debe tener al menos 6 caracteres',
      'confirmaContrasena': 'Confirma tu contraseña',
      'contrasenasNoCoinciden': 'Las contraseñas no coinciden',
    },
    'en': {
      'pedidoTitle': 'Order',
      'volverTooltip': 'Back',
      'editarPedido': 'Edit Order',
      'estadoPedido': 'Order Status',
      'detallesPedido': 'Order Details',
      'cliente': 'Customer',
      'fecha': 'Date',
      'total': 'Total',
      'productos': 'Products',
      'cantidad': 'Quantity',
      'precio': 'Price',
      'subtotal': 'Subtotal',
      'historialCambios': 'Change History',
      'imprimirPedido': 'Print Order',
      'cancelarPedido': 'Cancel Order',
      'completarPedido': 'Complete Order',
      'confirmarCancelacion': 'Are you sure you want to cancel this order?',
      'confirmarCompletar': 'Are you sure you want to mark this order as completed?',
      'si': 'Yes',
      'no': 'No',
      'cargando': 'Loading...',
      'error': 'Error loading order',
      'reintentar': 'Retry',
      'ingresaCorreo': 'Enter your email',
      'correoInvalido': 'Invalid email',
      'ingresaContrasena': 'Enter your password',
      'contrasenaCorta': 'Password must be at least 6 characters',
      'confirmaContrasena': 'Confirm your password',
      'contrasenasNoCoinciden': 'Passwords do not match',
    },
  };

  String get pedidoTitle => _localizedValues[locale.languageCode]?['pedidoTitle'] ?? '';
  String get volverTooltip => _localizedValues[locale.languageCode]?['volverTooltip'] ?? '';
  String get editarPedido => _localizedValues[locale.languageCode]?['editarPedido'] ?? '';
  String get estadoPedido => _localizedValues[locale.languageCode]?['estadoPedido'] ?? '';
  String get detallesPedido => _localizedValues[locale.languageCode]?['detallesPedido'] ?? '';
  String get cliente => _localizedValues[locale.languageCode]?['cliente'] ?? '';
  String get fecha => _localizedValues[locale.languageCode]?['fecha'] ?? '';
  String get total => _localizedValues[locale.languageCode]?['total'] ?? '';
  String get productos => _localizedValues[locale.languageCode]?['productos'] ?? '';
  String get cantidad => _localizedValues[locale.languageCode]?['cantidad'] ?? '';
  String get precio => _localizedValues[locale.languageCode]?['precio'] ?? '';
  String get subtotal => _localizedValues[locale.languageCode]?['subtotal'] ?? '';
  String get historialCambios => _localizedValues[locale.languageCode]?['historialCambios'] ?? '';
  String get imprimirPedido => _localizedValues[locale.languageCode]?['imprimirPedido'] ?? '';
  String get cancelarPedido => _localizedValues[locale.languageCode]?['cancelarPedido'] ?? '';
  String get completarPedido => _localizedValues[locale.languageCode]?['completarPedido'] ?? '';
  String get confirmarCancelacion => _localizedValues[locale.languageCode]?['confirmarCancelacion'] ?? '';
  String get confirmarCompletar => _localizedValues[locale.languageCode]?['confirmarCompletar'] ?? '';
  String get si => _localizedValues[locale.languageCode]?['si'] ?? '';
  String get no => _localizedValues[locale.languageCode]?['no'] ?? '';
  String get cargando => _localizedValues[locale.languageCode]?['cargando'] ?? '';
  String get error => _localizedValues[locale.languageCode]?['error'] ?? '';
  String get reintentar => _localizedValues[locale.languageCode]?['reintentar'] ?? '';
  String get ingresaCorreo => _localizedValues[locale.languageCode]?['ingresaCorreo'] ?? '';
  String get correoInvalido => _localizedValues[locale.languageCode]?['correoInvalido'] ?? '';
  String get ingresaContrasena => _localizedValues[locale.languageCode]?['ingresaContrasena'] ?? '';
  String get contrasenaCorta => _localizedValues[locale.languageCode]?['contrasenaCorta'] ?? '';
  String get confirmaContrasena => _localizedValues[locale.languageCode]?['confirmaContrasena'] ?? '';
  String get contrasenasNoCoinciden => _localizedValues[locale.languageCode]?['contrasenasNoCoinciden'] ?? '';
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}