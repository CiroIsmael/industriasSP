import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../styles/app_styles.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'is_dark_mode';
  
  bool _isDarkMode = false;
  bool _isLoading = true;
  String? _error;

  ThemeProvider() {
    _loadThemePreference();
  }

  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  ThemeData get themeData => _isDarkMode 
      ? AppStyles.getDarkTheme() 
      : AppStyles.getLightTheme();
      
  ThemeData get lightTheme => AppStyles.getLightTheme();
  
  ThemeData get darkTheme => AppStyles.getDarkTheme();
  
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  set isDarkMode(bool value) {
    if (_isDarkMode != value) {
      _isDarkMode = value;
      _saveThemePreference();
      notifyListeners();
    }
  }

  void toggleTheme() {
    isDarkMode = !_isDarkMode;
  }

  Future<void> _loadThemePreference() async {
    try {
      _isLoading = true;
      _error = null;
      
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool(_themeKey) ?? false;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Error loading theme preference: $e';
      // Usar valor por defecto en caso de error
      _isDarkMode = false;
      notifyListeners();
    }
  }

  Future<void> _saveThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, _isDarkMode);
    } catch (e) {
      _error = 'Error saving theme preference: $e';
      notifyListeners();
      // Revertir cambios en caso de error
      _isDarkMode = !_isDarkMode;
      notifyListeners();
    }
  }

  // Reiniciar a valores por defecto
  Future<void> resetToDefault() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_themeKey);
      _isDarkMode = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Error resetting theme: $e';
      notifyListeners();
    }
  }
}

// Extension mejorada para acceder al ThemeProvider
extension ThemeProviderExtension on BuildContext {
  ThemeProvider get themeProvider => Provider.of<ThemeProvider>(this, listen: false);
  
  bool get isDarkMode => Provider.of<ThemeProvider>(this, listen: true).isDarkMode;
  
  bool get isThemeLoading => Provider.of<ThemeProvider>(this, listen: true).isLoading;
  
  String? get themeError => Provider.of<ThemeProvider>(this, listen: true).error;
  
  void toggleTheme() => themeProvider.toggleTheme();
  
  Future<void> resetTheme() => themeProvider.resetToDefault();
}

// Widget para manejar el estado de carga/error del tema
class ThemeBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ThemeData theme) builder;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const ThemeBuilder({
    super.key,
    required this.builder,
    this.loadingWidget,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        if (themeProvider.isLoading) {
          return loadingWidget ?? const Center(child: CircularProgressIndicator());
        }
        
        if (themeProvider.error != null) {
          return errorWidget ?? _DefaultErrorWidget(error: themeProvider.error!);
        }
        
        return builder(context, themeProvider.themeData);
      },
    );
  }
}

class _DefaultErrorWidget extends StatelessWidget {
  final String error;

  const _DefaultErrorWidget({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error loading theme',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.themeProvider.resetToDefault(),
            child: const Text('Reset to default'),
          ),
        ],
      ),
    );
  }
}

// Mixin para acceder fácilmente al tema en cualquier widget
mixin ThemeMixin<T extends StatefulWidget> on State<T> {
  ThemeData get theme => Theme.of(context);
  
  bool get isDarkMode => context.isDarkMode;
  
  ColorScheme get colorScheme => Theme.of(context).colorScheme;
  
  TextTheme get textTheme => Theme.of(context).textTheme;
  
  void toggleTheme() => context.toggleTheme();
}

// Ejemplo de uso en un widget
class ThemedWidget extends StatefulWidget {
  const ThemedWidget({super.key});

  @override
  State<ThemedWidget> createState() => _ThemedWidgetState();
}

class _ThemedWidgetState extends State<ThemedWidget> with ThemeMixin {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorScheme.surface,
      child: Text(
        'Hello Themed World',
        style: textTheme.headlineMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}