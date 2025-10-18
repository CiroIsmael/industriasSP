import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/navigation_service.dart';
import '../styles/app_styles.dart';

/// Widget de navegación mejorado con breadcrumbs y funcionalidades avanzadas
class EnhancedNavigationBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBreadcrumbs;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  
  const EnhancedNavigationBar({
    super.key,
    required this.title,
    this.actions,
    this.showBreadcrumbs = true,
    this.showBackButton = true,
    this.onBackPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    final navigationService = NavigationService.instance;
    final breadcrumbs = navigationService.getBreadcrumbs();
    
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: foregroundColor ?? Theme.of(context).appBarTheme.foregroundColor,
            ),
          ),
          if (showBreadcrumbs && breadcrumbs.length > 1)
            BreadcrumbNavigation(
              items: breadcrumbs,
              onTap: (route) => navigationService.navigateFromBreadcrumb(context, route),
            ),
        ],
      ),
      leading: showBackButton && navigationService.canGoBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: onBackPressed ?? () => navigationService.goBack(context),
              tooltip: 'Volver atrás',
            )
          : null,
      actions: [
        ...?actions,
        if (navigationService.navigationHistory.length > 2)
          PopupMenuButton<String>(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de navegación',
            onSelected: (route) => navigationService.navigateFromBreadcrumb(context, route),
            itemBuilder: (context) {
              return navigationService.navigationHistory.reversed
                  .take(5)
                  .map((route) {
                final routeInfo = navigationService._getRouteInfo(route);
                return PopupMenuItem<String>(
                  value: route,
                  child: Row(
                    children: [
                      Icon(routeInfo.icon, size: 16),
                      const SizedBox(width: 8),
                      Text(routeInfo.title),
                    ],
                  ),
                );
              }).toList();
            },
          ),
      ],
      backgroundColor: backgroundColor ?? Theme.of(context).appBarTheme.backgroundColor,
      foregroundColor: foregroundColor ?? Theme.of(context).appBarTheme.foregroundColor,
      elevation: elevation,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight + (showBreadcrumbs ? 32 : 0),
  );
}

/// Widget de carga con animación personalizada
class LoadingOverlay extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingText;
  final Color? backgroundColor;
  
  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingText,
    this.backgroundColor,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));
  }

  @override
  void didUpdateWidget(LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.isLoading)
          AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Container(
                  color: widget.backgroundColor ?? Colors.black.withOpacity(0.5),
                  child: Center(
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                              if (widget.loadingText != null) ...
                                [
                                  const SizedBox(height: 16),
                                  Text(
                                    widget.loadingText!,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Widget de navegación por gestos
class GestureNavigationWrapper extends StatefulWidget {
  final Widget child;
  final bool enableSwipeBack;
  final bool enableSwipeForward;
  final VoidCallback? onSwipeBack;
  final VoidCallback? onSwipeForward;
  
  const GestureNavigationWrapper({
    super.key,
    required this.child,
    this.enableSwipeBack = true,
    this.enableSwipeForward = false,
    this.onSwipeBack,
    this.onSwipeForward,
  });

  @override
  State<GestureNavigationWrapper> createState() => _GestureNavigationWrapperState();
}

class _GestureNavigationWrapperState extends State<GestureNavigationWrapper> {
  double _dragDistance = 0;
  bool _isDragging = false;
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (details) {
        _isDragging = true;
        _dragDistance = 0;
      },
      onHorizontalDragUpdate: (details) {
        if (_isDragging) {
          setState(() {
            _dragDistance += details.delta.dx;
          });
        }
      },
      onHorizontalDragEnd: (details) {
        if (_isDragging) {
          _isDragging = false;
          
          // Swipe hacia la derecha (volver atrás)
          if (_dragDistance > 100 && widget.enableSwipeBack) {
            widget.onSwipeBack?.call() ?? NavigationService.instance.goBack(context);
          }
          // Swipe hacia la izquierda (avanzar)
          else if (_dragDistance < -100 && widget.enableSwipeForward) {
            widget.onSwipeForward?.call();
          }
          
          setState(() {
            _dragDistance = 0;
          });
        }
      },
      child: Transform.translate(
        offset: Offset(_isDragging ? _dragDistance * 0.3 : 0, 0),
        child: widget.child,
      ),
    );
  }
}

/// Widget de indicador de navegación
class NavigationIndicator extends StatelessWidget {
  final int currentIndex;
  final int totalPages;
  final Function(int) onPageChanged;
  final Color? activeColor;
  final Color? inactiveColor;
  
  const NavigationIndicator({
    super.key,
    required this.currentIndex,
    required this.totalPages,
    required this.onPageChanged,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        final isActive = index == currentIndex;
        return GestureDetector(
          onTap: () => onPageChanged(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive
                  ? (activeColor ?? Theme.of(context).primaryColor)
                  : (inactiveColor ?? Theme.of(context).primaryColor.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}

/// Extensión del NavigationService para acceso a métodos privados
extension NavigationServiceExtension on NavigationService {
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
}