import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'providers/theme_provider.dart';
import 'providers/kpi_provider.dart';
import 'providers/project_provider.dart';
import 'providers/resource_provider.dart';
import 'providers/report_provider.dart';
import 'providers/efficiency_provider.dart';
import 'providers/production_calendar_provider.dart';
import 'providers/notification_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/pedido_provider.dart';
import 'presentation/providers/producto_provider.dart';
import 'services/notification_service.dart';
import 'widgets/gesture_navigation.dart';
import 'widgets/loading_animations.dart';
import 'utils/navigation_service.dart';
import 'routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => KpiProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => ResourceProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => EfficiencyProvider()),
        ChangeNotifierProvider(create: (_) => ProductionCalendarProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => PedidoProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductoProvider()),
      ],
      child: const MiApp(),
    ),
  );
}

class MiApp extends StatefulWidget {
  const MiApp({super.key});

  @override
  State<MiApp> createState() => _MiAppState();
}

class _MiAppState extends State<MiApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeNotificationService();
    });
  }

  Future<void> _initializeNotificationService() async {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    await NotificationService().initialize(notificationProvider);
    await NotificationService().createNotificationChannels();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          title: 'Gestión Industrial',
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.0), // Previene el escalado de texto
              ),
              child: GestureNavigationWrapper(
                enableSwipeNavigation: true,
                enableKeyboardShortcuts: true,
                swipeThreshold: 100.0,
                child: PageTransitionLoader(
                  isLoading: NavigationService.isLoading,
                  loadingMessage: NavigationService.loadingMessage,
                  loadingType: NavigationService.loadingType,
                  child: child!,
                ),
              ),
            );
          },
        );
      },
    );
  }
}