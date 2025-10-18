// producto_repository.dart
import 'package:dartz/dartz.dart';

import '../entities/producto_entity.dart';
import '../../core/error/failures.dart';

/// Contrato abstracto para el repositorio de productos
/// 
/// Define las operaciones CRUD y de consulta para productos
/// que deben ser implementadas por cualquier fuente de datos.
abstract class ProductoRepository {
  /// Obtiene todos los productos con opciones de filtrado
  /// 
  /// [estadoFilter] Filtra por estado del producto
  /// [searchQuery] Busca por nombre o descripción
  /// [sortByDate] Ordena por fecha de creación (descendente)
  /// 
  /// Retorna [List<ProductoEntity>] o [Failure] en caso de error
  Future<Either<Failure, List<ProductoEntity>>> getProductos({
    String? estadoFilter,
    String? searchQuery,
    bool sortByDate = false,
  });

  /// Obtiene un producto por su ID
  /// 
  /// Retorna [ProductoEntity] o [CacheFailure] si no se encuentra
  Future<Either<Failure, ProductoEntity>> getProductoById(String id);

  /// Agrega un nuevo producto
  /// 
  /// Retorna el [ProductoEntity] creado con ID generado
  /// Retorna [ValidationFailure] si los datos son inválidos
  Future<Either<Failure, ProductoEntity>> addProducto(ProductoEntity producto);

  /// Actualiza un producto existente
  /// 
  /// Retorna el [ProductoEntity] actualizado
  /// Retorna [CacheFailure] si el producto no existe
  Future<Either<Failure, ProductoEntity>> updateProducto(ProductoEntity producto);

  /// Elimina un producto por ID
  /// 
  /// Retorna [CacheFailure] si el producto no existe
  Future<Either<Failure, void>> deleteProducto(String id);

  /// Obtiene productos filtrados por estado
  Future<Either<Failure, List<ProductoEntity>>> getProductosByEstado(String estado);

  /// Busca productos por término de búsqueda
  Future<Either<Failure, List<ProductoEntity>>> searchProductos(String query);

  /// Obtiene estadísticas de productos por estado
  Future<Either<Failure, Map<String, int>>> getProductStats();

  /// Obtiene el número total de productos
  Future<Either<Failure, int>> getProductCount();
}