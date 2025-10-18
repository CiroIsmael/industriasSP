import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/productos_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/registro_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/nuevo_pedido_screen.dart';
import 'screens/detalle_pedido_screen.dart';
import 'screens/panel_control_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/kanban_board_screen.dart';
import 'screens/create_task_screen.dart';
import 'screens/timeline_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/assign_resource_screen.dart';
import 'screens/project_settings_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/report_detail_screen.dart';
import 'screens/performance_charts_screen.dart';
import 'screens/efficiency_indicators_screen.dart';
import 'screens/production_calendar_screen.dart';
import 'screens/notification_center_screen.dart';
import 'models/report_model.dart';
import 'models/resource_model.dart';
import 'utils/page_transitions.dart';
import 'utils/navigation_service.dart';

// Configuración de rutas usando GoRouter para mejor navegación
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      pageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
        child: SplashScreen(),
        state: state,
        duration: const Duration(milliseconds: 800),
      ),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) => TransitionType.slideRight.buildTransition(
        child: LoginScreen(),
        state: state,
      ),
    ),
    GoRoute(
      path: '/registro',
      name: 'registro',
      pageBuilder: (context, state) => TransitionType.slideBottom.buildTransition(
        child: RegistroScreen(),
        state: state,
      ),
    ),
    GoRoute(
      path: '/',
      name: 'home',
      pageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
        child: ProductosScreen(),
        state: state,
      ),
      routes: [
        GoRoute(
          path: 'nuevo-pedido',
          name: 'nuevoPedido',
          pageBuilder: (context, state) => TransitionType.slideRight.buildTransition(
            child: NuevoPedidoScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'detalle-pedido/:id',
          name: 'detallePedido',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return TransitionType.slideRight.buildTransition(
              child: DetallePedidoScreen(pedidoId: id),
              state: state,
            );
          },
        ),
        GoRoute(
          path: 'panel-control',
          name: 'panelControl',
          pageBuilder: (context, state) => TransitionType.slideLeft.buildTransition(
            child: PanelControlScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'dashboard',
          name: 'dashboard',
          pageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
            child: const DashboardScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'projects',
          name: 'projects',
          pageBuilder: (context, state) => TransitionType.slideRight.buildTransition(
            child: const ProjectsScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'kanban',
          name: 'kanban',
          pageBuilder: (context, state) => TransitionType.slideLeft.buildTransition(
            child: const KanbanBoardScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'create-task',
          name: 'createTask',
          pageBuilder: (context, state) => TransitionType.slideBottom.buildTransition(
            child: const CreateTaskScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'timeline',
          name: 'timeline',
          pageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
            child: const TimelineScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'resources',
          name: 'resources',
          pageBuilder: (context, state) => TransitionType.slideRight.buildTransition(
            child: const ResourcesScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'reports',
          name: 'reports',
          pageBuilder: (context, state) => TransitionType.slideLeft.buildTransition(
            child: const ReportsScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'assign-resource',
          name: 'assignResource',
          pageBuilder: (context, state) {
            final args = state.extra;
            Widget child;
            if (args is Resource) {
              child = AssignResourceScreen(resource: args);
            } else {
              child = const ResourcesScreen();
            }
            return TransitionType.modal.buildTransition(
              child: child,
              state: state,
            );
          },
        ),
        GoRoute(
          path: 'performance-charts',
          name: 'performanceCharts',
          pageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
            child: const PerformanceChartsScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'efficiency-indicators',
          name: 'efficiencyIndicators',
          pageBuilder: (context, state) => TransitionType.slideRight.buildTransition(
            child: const EfficiencyIndicatorsScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'production-calendar',
          name: 'productionCalendar',
          pageBuilder: (context, state) => TransitionType.slideLeft.buildTransition(
            child: const ProductionCalendarScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'notifications',
          name: 'notifications',
          pageBuilder: (context, state) => TransitionType.slideBottom.buildTransition(
            child: const NotificationCenterScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'project-settings',
          name: 'projectSettings',
          pageBuilder: (context, state) => TransitionType.modal.buildTransition(
            child: const ProjectSettingsScreen(),
            state: state,
          ),
        ),
        GoRoute(
          path: 'report-detail/:reportId',
          name: 'reportDetail',
          pageBuilder: (context, state) {
            final reportId = state.pathParameters['reportId']!;
            // TODO: Get report from provider using reportId
            // For now, create a dummy report
            final report = Report(
              id: reportId,
              title: 'Reporte de Ejemplo',
              description: 'Descripción del reporte',
              type: ReportType.projectSummary,
              period: ReportPeriod.monthly,
              startDate: DateTime.now().subtract(const Duration(days: 30)),
              endDate: DateTime.now(),
              generatedAt: DateTime.now(),
              generatedBy: 'Usuario',
              data: {},
              filters: {},
              charts: [],
              tables: [],
              summary: const ReportSummary(
                metrics: {},
                keyInsights: ['Reporte de ejemplo'],
                recommendations: ['Configurar datos reales'],
                kpis: {},
              ),
            );
            return TransitionType.slideRight.buildTransition(
              child: ReportDetailScreen(report: report),
              state: state,
            );
          },
        ),
      ],
    ),
  ],
  errorPageBuilder: (context, state) => TransitionType.fadeScale.buildTransition(
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Error de Navegación'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => NavigationService.instance.goBack(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'La ruta "${state.fullPath}" no existe',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => NavigationService.instance.navigateAndClearStack(context, '/'),
              icon: const Icon(Icons.home),
              label: const Text('Ir al Inicio'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => NavigationService.instance.goBack(context),
              child: const Text('Volver Atrás'),
            ),
          ],
        ),
      ),
    ),
    state: state,
  ),
);

// Rutas legacy para compatibilidad con navegación tradicional
final Map<String, WidgetBuilder> legacyRoutes = {
  '/': (context) => ProductosScreen(),
  '/pedidos': (context) => ProductosScreen(), // Alias para productos
};