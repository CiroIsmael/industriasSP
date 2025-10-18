import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/navigation_service.dart';
import '../widgets/loading_animations.dart';

/// Widget que envuelve la aplicación para habilitar navegación por gestos
class GestureNavigationWrapper extends StatefulWidget {
  final Widget child;
  final bool enableSwipeNavigation;
  final bool enableKeyboardShortcuts;
  final double swipeThreshold;
  
  const GestureNavigationWrapper({
    super.key,
    required this.child,
    this.enableSwipeNavigation = true,
    this.enableKeyboardShortcuts = true,
    this.swipeThreshold = 100.0,
  });

  @override
  State<GestureNavigationWrapper> createState() => _GestureNavigationWrapperState();
}

class _GestureNavigationWrapperState extends State<GestureNavigationWrapper> {
  final FocusNode _focusNode = FocusNode();
  
  @override
  void initState() {
    super.initState();
    if (widget.enableKeyboardShortcuts) {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    
    // Envolver con detector de gestos si está habilitado
    if (widget.enableSwipeNavigation) {
      child = GestureDetector(
        onPanEnd: _handlePanEnd,
        child: child,
      );
    }
    
    // Envolver con detector de teclado si está habilitado
    if (widget.enableKeyboardShortcuts) {
      child = KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        child: child,
      );
    }
    
    return child;
  }

  void _handlePanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    final dx = velocity.dx;
    final dy = velocity.dy;
    
    // Detectar swipe horizontal (izquierda/derecha)
    if (dx.abs() > dy.abs() && dx.abs() > widget.swipeThreshold) {
      if (dx > 0) {
        // Swipe hacia la derecha - ir atrás
        _navigateBack();
      } else {
        // Swipe hacia la izquierda - ir adelante (si hay historial)
        _navigateForward();
      }
    }
    // Detectar swipe vertical (arriba/abajo)
    else if (dy.abs() > dx.abs() && dy.abs() > widget.swipeThreshold) {
      if (dy < 0) {
        // Swipe hacia arriba - mostrar menú de navegación rápida
        _showQuickNavigation();
      } else {
        // Swipe hacia abajo - refrescar página actual
        _refreshCurrentPage();
      }
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final isCtrlPressed = HardwareKeyboard.instance.isControlPressed;
      final isAltPressed = HardwareKeyboard.instance.isAltPressed;
      
      // Ctrl + flecha izquierda - ir atrás
      if (isCtrlPressed && event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _navigateBack();
      }
      // Ctrl + flecha derecha - ir adelante
      else if (isCtrlPressed && event.logicalKey == LogicalKeyboardKey.arrowRight) {
        _navigateForward();
      }
      // Alt + H - ir al home
      else if (isAltPressed && event.logicalKey == LogicalKeyboardKey.keyH) {
        _navigateToHome();
      }
      // Alt + D - ir al dashboard
      else if (isAltPressed && event.logicalKey == LogicalKeyboardKey.keyD) {
        _navigateToDashboard();
      }
      // Alt + P - ir a proyectos
      else if (isAltPressed && event.logicalKey == LogicalKeyboardKey.keyP) {
        _navigateToProjects();
      }
      // Alt + R - ir a reportes
      else if (isAltPressed && event.logicalKey == LogicalKeyboardKey.keyR) {
        _navigateToReports();
      }
      // F5 - refrescar
      else if (event.logicalKey == LogicalKeyboardKey.f5) {
        _refreshCurrentPage();
      }
      // Escape - cerrar modal o ir atrás
      else if (event.logicalKey == LogicalKeyboardKey.escape) {
        _handleEscape();
      }
    }
  }

  void _navigateBack() {
    final navigationService = NavigationService();
    if (navigationService.canGoBack) {
      navigationService.goBack(
        context,
        showLoading: true,
        loadingMessage: 'Navegando...',
        loadingType: LoadingType.wave,
      );
    }
  }

  void _navigateForward() {
    // Implementar lógica de navegación hacia adelante si es necesario
    // Por ahora, mostrar un mensaje
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No hay páginas hacia adelante'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _navigateToHome() {
    NavigationService().navigateTo(
      context,
      '/',
      showLoading: true,
      loadingMessage: 'Yendo al inicio...',
      loadingType: LoadingType.pulse,
    );
  }

  void _navigateToDashboard() {
    NavigationService().navigateTo(
      context,
      '/dashboard',
      showLoading: true,
      loadingMessage: 'Cargando dashboard...',
      loadingType: LoadingType.pulse,
    );
  }

  void _navigateToProjects() {
    NavigationService().navigateTo(
      context,
      '/projects',
      showLoading: true,
      loadingMessage: 'Cargando proyectos...',
      loadingType: LoadingType.wave,
    );
  }

  void _navigateToReports() {
    NavigationService().navigateTo(
      context,
      '/reports',
      showLoading: true,
      loadingMessage: 'Cargando reportes...',
      loadingType: LoadingType.dots,
    );
  }

  void _refreshCurrentPage() {
    // Mostrar indicador de recarga
    NavigationService.setLoadingState(
      true,
      'Actualizando...',
      LoadingType.spinner,
    );
    
    // Simular recarga
    Future.delayed(const Duration(milliseconds: 1000), () {
      NavigationService.setLoadingState(false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Página actualizada'),
          duration: Duration(seconds: 1),
        ),
      );
    });
  }

  void _handleEscape() {
    // Intentar cerrar modal primero
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      // Si no hay modal, ir atrás en la navegación
      _navigateBack();
    }
  }

  void _showQuickNavigation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickNavigationMenu(),
    );
  }
}

/// Menú de navegación rápida
class QuickNavigationMenu extends StatelessWidget {
  const QuickNavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.navigation,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                Text(
                  'Navegación Rápida',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  iconSize: 20,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildQuickNavItem(
                  context,
                  icon: Icons.home,
                  title: 'Inicio',
                  subtitle: 'Ir a la página principal',
                  onTap: () {
                    Navigator.of(context).pop();
                    NavigationService().navigateTo(context, '/');
                  },
                ),
                _buildQuickNavItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  subtitle: 'Panel de control',
                  onTap: () {
                    Navigator.of(context).pop();
                    NavigationService().navigateTo(context, '/dashboard');
                  },
                ),
                _buildQuickNavItem(
                  context,
                  icon: Icons.folder_open,
                  title: 'Proyectos',
                  subtitle: 'Gestión de proyectos',
                  onTap: () {
                    Navigator.of(context).pop();
                    NavigationService().navigateTo(context, '/projects');
                  },
                ),
                _buildQuickNavItem(
                  context,
                  icon: Icons.assessment,
                  title: 'Reportes',
                  subtitle: 'Análisis y reportes',
                  onTap: () {
                    Navigator.of(context).pop();
                    NavigationService().navigateTo(context, '/reports');
                  },
                ),
                _buildQuickNavItem(
                  context,
                  icon: Icons.view_kanban,
                  title: 'Kanban',
                  subtitle: 'Tablero de tareas',
                  onTap: () {
                    Navigator.of(context).pop();
                    NavigationService().navigateTo(context, '/kanban');
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(
              'Atajos: Alt+H (Inicio), Alt+D (Dashboard), Alt+P (Proyectos), Alt+R (Reportes)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickNavItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Extension para agregar un tipo de transición deslizante
extension LoadingTypeExtension on LoadingType {
  static const LoadingType slideTransition = LoadingType.wave;
  static const LoadingType fadeScale = LoadingType.pulse;
}