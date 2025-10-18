// dependency_injection.dart
import 'package:provider/provider.dart';


import '../../data/datasources/auth_mock_datasource.dart';
import '../../data/datasources/producto_local_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/producto_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/producto_repository.dart';
import '../../domain/usecases/add_producto_usecase.dart';
import '../../domain/usecases/delete_producto_usecase.dart';
import '../../domain/usecases/get_producto_by_id_usecase.dart';
import '../../domain/usecases/get_productos_usecase.dart';
import '../../domain/usecases/update_producto_usecase.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/producto_provider.dart';
import '../../providers/theme_provider.dart';

/// Clase centralizada para la inyección de dependencias
/// 
/// Gestiona la creación y configuración de todas las dependencias
/// de la aplicación siguiendo el principio de inversión de dependencias.
class DependencyInjection {
  // Instancias singleton lazy para optimizar memoria
  static ProductoLocalDataSource? _productoLocalDataSource;
  static AuthMockDataSource? _authMockDataSource;
  static ProductoRepository? _productoRepository;
  static AuthRepository? _authRepository;

  // Método para configurar todas las dependencias
  static List<ChangeNotifierProvider> get providers => [
    // Provider para el tema
    ChangeNotifierProvider<ThemeProvider>(
      create: (_) => ThemeProvider(),
      lazy: false, // Cargar inmediatamente ya que es esencial
    ),
    
    // Provider para autenticación (prioridad alta)
    ChangeNotifierProvider<AuthProvider>(
      create: (context) => AuthProvider(),
      lazy: false, // Cargar inmediatamente para verificar autenticación
    ),
    
    // Provider para productos (independiente por simplicidad)
    ChangeNotifierProvider<ProductoProvider>(
      create: (context) => ProductoProvider(),
      lazy: false,
    ),
  ];
  
  /// Datasources con singleton pattern
  static ProductoLocalDataSource get productoLocalDataSource {
    _productoLocalDataSource ??= ProductoLocalDataSource();
    return _productoLocalDataSource!;
  }
      
  static AuthMockDataSource get authMockDataSource {
    _authMockDataSource ??= AuthMockDataSource();
    return _authMockDataSource!;
  }
  
  /// Repositories con singleton pattern
  static ProductoRepository get productoRepository {
    _productoRepository ??= ProductoRepositoryImpl(productoLocalDataSource);
    return _productoRepository!;
  }
      
  static AuthRepository get authRepository {
    _authRepository ??= AuthRepositoryImpl(authMockDataSource);
    return _authRepository!;
  }
  
  /// Use cases - Productos (creados on-demand)
  static GetProductosUseCase get getProductosUseCase => 
      GetProductosUseCase(productoRepository);
      
  static GetProductoByIdUseCase get getProductoByIdUseCase => 
      GetProductoByIdUseCase(productoRepository);
      
  static AddProductoUseCase get addProductoUseCase => 
      AddProductoUseCase(productoRepository);
      
  static UpdateProductoUseCase get updateProductoUseCase => 
      UpdateProductoUseCase(productoRepository);
      
  static DeleteProductoUseCase get deleteProductoUseCase => 
      DeleteProductoUseCase(productoRepository);
      
  /// Use cases - Autenticación (creados on-demand)
  static SignInUseCase get signInUseCase => 
      SignInUseCase(authRepository);
      
  static SignUpUseCase get signUpUseCase => 
      SignUpUseCase(authRepository);
      
  static SignOutUseCase get signOutUseCase => 
      SignOutUseCase(authRepository);
      
  static GetCurrentUserUseCase get getCurrentUserUseCase => 
      GetCurrentUserUseCase(authRepository);
      
  static SendPasswordResetEmailUseCase get sendPasswordResetEmailUseCase => 
      SendPasswordResetEmailUseCase(authRepository);
      
  static IsSignedInUseCase get isSignedInUseCase => 
      IsSignedInUseCase(authRepository);

  /// Método para resetear todas las dependencias (útil para testing)
  static void reset() {
    _productoLocalDataSource = null;
    _authMockDataSource = null;
    _productoRepository = null;
    _authRepository = null;
  }
}