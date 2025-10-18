import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'page_transitions.dart';
import '../widgets/loading_animations.dart';

/// Servicio de navegación centralizado para gestionar la navegación de la app
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  static NavigationService get instance => _instance;

  /// Stack para mantener el historial de navegación
  final List<String> _navigationHistory = [];
  
  /// Estado de carga
  static bool _isLoading = false;
  static String? _loadingMessage;
  static LoadingType _loadingType = LoadingType.pulse;
  
  /// Getters para el estado de carga
  static bool get isLoading => _isLoading;
  static String? get loadingMessage => _loadingMessage;
  static LoadingType get loadingType => _loadingType;
  
  /// Getter para obtener el historial de navegación
  List<String> get navigationHistory => List.unmodifiable(_navigationHistory);
  
  /// Getter para obtener la ruta actual
  String? get currentRoute => _navigationHistory.isNotEmpty ? _navigationHistory.last : null;
  
  /// Getter para verificar si se puede navegar hacia atrás
  bool get canGoBack => _navigationHistory.length > 1;

  /// Navegar a una ruta específica con transición personalizada
  Future<void> navigateTo(
    BuildContext context,
    String route, {
    TransitionType transition = TransitionType.slideRight,
    Duration? duration,
    Object? extra,
    Map<String, String>? pathParameters,
    Map<String, dynamic>? queryParameters,
    bool showLoading = false,
    String? loadingMessage,
    LoadingType loadingType = LoadingType.pulse,
  }) async {
    if (showLoading) {
      setLoadingState(true, loadingMessage, loadingType);
    }
    
    try {
      _addToHistory(route);
      
      if (pathParameters != null || queryParameters != null || extra != null) {
        context.goNamed(
          _getRouteNameFromPath(route),
          pathParameters: pathParameters ?? {},
          queryParameters: queryParameters ?? {},
          extra: extra,
        );
      } else {
        context.go(route);
      }
      
      // Simular delay para mostrar loading si es necesario
      if (showLoading) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } finally {
      if (showLoading) {
        setLoadingState(false);
      }
    }
  }

  /// Navegar hacia atrás con animación
  void goBack(
    BuildContext context, {
    bool showLoading = false,
    String? loadingMessage,
    LoadingType loadingType = LoadingType.pulse,
  }) {
    if (showLoading) {
      setLoadingState(true, loadingMessage, loadingType);
    }
    
    if (canGoBack) {
      _navigationHistory.removeLast();
      final previousRoute = _navigationHistory.last;
      context.go(previousRoute);
    } else {
      // Si no hay historial, ir a la pantalla principal
      context.go('/');
    }
    
    if (showLoading) {
      Future.delayed(const Duration(milliseconds: 300), () {
        setLoadingState(false);
      });
    }
  }

  /// Reemplazar la ruta actual
  void replaceCurrent(
    BuildContext context,
    String route, {
    TransitionType transition = TransitionType.fadeScale,
    Duration? duration,
    Object? extra,
    bool showLoading = false,
    String? loadingMessage,
    LoadingType loadingType = LoadingType.pulse,
  }) {
    if (showLoading) {
      setLoadingState(true, loadingMessage, loadingType);
    }
    
    if (_navigationHistory.isNotEmpty) {
      _navigationHistory.removeLast();
    }
    _addToHistory(route);
    context.pushReplacement(route, extra: extra);
    
    if (showLoading) {
      Future.delayed(const Duration(milliseconds: 500), () {
        setLoadingState(false);
      });
    }
  }

  /// Limpiar el stack y navegar a una nueva ruta
  void navigateAndClearStack(
    BuildContext context,
    String route, {
    TransitionType transition = TransitionType.fadeScale,
    Duration? duration,
    bool showLoading = false,
    String? loadingMessage,
    LoadingType loadingType = LoadingType.pulse,
  }) {
    if (showLoading) {
      setLoadingState(true, loadingMessage, loadingType);
    }
    
    _navigationHistory.clear();
    _addToHistory(route);
    context.go(route);
    
    if (showLoading) {
      Future.delayed(const Duration(milliseconds: 500), () {
        setLoadingState(false);
      });
    }
  }

  /// Navegar a una ruta modal
  Future<T?> showModal<T>(
    BuildContext context,
    String route, {
    Duration? duration,
    Object? extra,
    bool showLoading = false,
    String? loadingMessage,
    LoadingType loadingType = LoadingType.pulse,
  }) {
    if (showLoading) {
      setLoadingState(true, loadingMessage, loadingType);
    }
    
    final result = context.push<T>(route, extra: extra);
    
    if (showLoading) {
      result.whenComplete(() => setLoadingState(false));
    }
    
    return result;
  }

  /// Cerrar modal actual
  void closeModal(BuildContext context, [dynamic result]) {
    context.pop(result);
    setLoadingState(false); // Asegurar que se quite el loading
  }
  
  /// Gestión del estado de carga
  static void setLoadingState(
    bool loading, [
    String? message,
    LoadingType? type,
  ]) {
    _isLoading = loading;
    _loadingMessage = message;
    if (type != null) {
      _loadingType = type;
    }
  }
  
  /// Mostrar loading screen completa
  static void showLoadingScreen({
    String? message,
    LoadingType type = LoadingType.pulse,
  }) {
    // Esta función necesitaría un contexto global o un overlay
    // Por ahora solo actualiza el estado
    setLoadingState(true, message, type);
  }
  
  /// Ocultar loading screen
  static void hideLoadingScreen() {
    setLoadingState(false);
  }

  /// Obtener breadcrumbs para la navegación actual
  List<BreadcrumbItem> getBreadcrumbs() {
    final breadcrumbs = <BreadcrumbItem>[];
    
    for (int i = 0; i < _navigationHistory.length; i++) {
      final route = _navigationHistory[i];
      final routeInfo = _getRouteInfo(route);
      
      breadcrumbs.add(BreadcrumbItem(
        title: routeInfo.title,
        route: route,
        icon: routeInfo.icon,
        isActive: i == _navigationHistory.length - 1,
      ));
    }
    
    return breadcrumbs;
  }

  /// Navegar a una ruta específica desde breadcrumbs
  void navigateFromBreadcrumb(BuildContext context, String route) {
    final index = _navigationHistory.indexOf(route);
    if (index != -1) {
      // Remover todas las rutas después de la seleccionada
      _navigationHistory.removeRange(index + 1, _navigationHistory.length);
      context.go(route);
    }
  }

  /// Agregar ruta al historial
  void _addToHistory(String route) {
    // Evitar duplicados consecutivos
    if (_navigationHistory.isEmpty || _navigationHistory.last != route) {
      _navigationHistory.add(route);
      
      // Limitar el historial a 10 elementos para evitar memoria excesiva
      if (_navigationHistory.length > 10) {
        _navigationHistory.removeAt(0);
      }
    }
  }

  /// Obtener información de la ruta
  RouteInfo _getRouteInfo(String route) {
    switch (route) {
      case '/':
        return RouteInfo('Productos', Icons.inventory);
      case '/login':
        return RouteInfo('Iniciar Sesión', Icons.login);
      case '/registro':
        return RouteInfo('Registro', Icons.person_add);
      case '/nuevo-pedido':
        return RouteInfo('Nuevo Pedido', Icons.shopping_cart);
      case '/panel-control':
        return RouteInfo('Panel de Control', Icons.dashboard);
      case '/dashboard':
        return RouteInfo('Dashboard', Icons.analytics);
      case '/projects':
        return RouteInfo('Proyectos', Icons.folder);
      case '/kanban':
        return RouteInfo('Kanban', Icons.view_kanban);
      case '/create-task':
        return RouteInfo('Crear Tarea', Icons.add_task);
      case '/timeline':
        return RouteInfo('Cronograma', Icons.timeline);
      case '/resources':
        return RouteInfo('Recursos', Icons.people);
      case '/reports':
        return RouteInfo('Reportes', Icons.assessment);
      case '/notifications':
        return RouteInfo('Notificaciones', Icons.notifications);
      default:
        return RouteInfo('Página', Icons.pages);
    }
  }

  /// Obtener nombre de ruta desde path
  String _getRouteNameFromPath(String path) {
    switch (path) {
      case '/':
        return 'home';
      case '/login':
        return 'login';
      case '/registro':
        return 'registro';
      case '/nuevo-pedido':
        return 'nuevoPedido';
      case '/panel-control':
        return 'panelControl';
      case '/dashboard':
        return 'dashboard';
      case '/projects':
        return 'projects';
      case '/kanban':
        return 'kanban';
      case '/create-task':
        return 'createTask';
      case '/timeline':
        return 'timeline';
      case '/resources':
        return 'resources';
      case '/reports':
        return 'reports';
      case '/notifications':
        return 'notifications';
      default:
        return path.replaceAll('/', '');
    }
  }

  /// Limpiar historial
  void clearHistory() {
    _navigationHistory.clear();
  }

  /// Verificar si una ruta requiere autenticación
  bool requiresAuth(String route) {
    const publicRoutes = ['/login', '/registro', '/splash'];
    return !publicRoutes.contains(route);
  }

  /// Obtener la ruta de redirección después del login
  String getRedirectRoute() {
    return _navigationHistory.isNotEmpty ? _navigationHistory.last : '/';
  }
}

/// Clase para información de ruta
class RouteInfo {
  final String title;
  final IconData icon;
  
  const RouteInfo(this.title, this.icon);
}

/// Clase para elementos de breadcrumb
class BreadcrumbItem {
  final String title;
  final String route;
  final IconData icon;
  final bool isActive;
  
  const BreadcrumbItem({
    required this.title,
    required this.route,
    required this.icon,
    this.isActive = false,
  });
}

/// Widget para mostrar breadcrumbs
class BreadcrumbNavigation extends StatelessWidget {
  final List<BreadcrumbItem> items;
  final Function(String) onTap;
  
  const BreadcrumbNavigation({
    super.key,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.length <= 1) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isLast = index == items.length - 1;
                  
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: item.isActive ? null : () => onTap(item.route),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item.isActive 
                                ? Theme.of(context).primaryColor.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.icon,
                                size: 16,
                                color: item.isActive
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: item.isActive ? FontWeight.w600 : FontWeight.normal,
                                  color: item.isActive
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!isLast) ...
                        [
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                          ),
                          const SizedBox(width: 4),
                        ],
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}