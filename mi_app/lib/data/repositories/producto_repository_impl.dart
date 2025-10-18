import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/producto_entity.dart';
import '../../domain/repositories/producto_repository.dart';
import '../datasources/producto_local_datasource.dart';
import '../models/producto_model.dart';

class ProductoRepositoryImpl implements ProductoRepository {
  final ProductoLocalDataSource localDataSource;

  ProductoRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<ProductoEntity>>> getProductos({
    String? estadoFilter,
    String? searchQuery,
    bool sortByDate = false,
  }) async {
    try {
      final productosModel = await localDataSource.getProductos();
      return Right(productosModel);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al obtener productos: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductoEntity>> getProductoById(String id) async {
    try {
      final productoModel = await localDataSource.getProductoById(id);
      return Right(productoModel);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al obtener producto: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductoEntity>> addProducto(ProductoEntity producto) async {
    try {
      final productoModel = ProductoModel.fromEntity(producto);
      final addedProducto = await localDataSource.addProducto(productoModel);
      return Right(addedProducto);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al añadir producto: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductoEntity>> updateProducto(ProductoEntity producto) async {
    try {
      final productoModel = ProductoModel.fromEntity(producto);
      final updatedProducto = await localDataSource.updateProducto(productoModel);
      return Right(updatedProducto);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al actualizar producto: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProducto(String id) async {
    try {
      await localDataSource.deleteProducto(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al eliminar producto: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductoEntity>>> getProductosByEstado(String estado) async {
    try {
      final productosModel = await localDataSource.getProductos();
      final filteredProductos = productosModel.where((producto) => 
        producto.estado.toLowerCase() == estado.toLowerCase()).toList();
      return Right(filteredProductos);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al obtener productos por estado: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductoEntity>>> searchProductos(String query) async {
    try {
      final productosModel = await localDataSource.getProductos();
      final filteredProductos = productosModel.where((producto) => 
        producto.nombre.toLowerCase().contains(query.toLowerCase()) ||
        producto.descripcion.toLowerCase().contains(query.toLowerCase())).toList();
      return Right(filteredProductos);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al buscar productos: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getProductStats() async {
    try {
      final productosModel = await localDataSource.getProductos();
      final stats = <String, int>{};
      for (final producto in productosModel) {
        stats[producto.estado] = (stats[producto.estado] ?? 0) + 1;
      }
      return Right(stats);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al obtener estadísticas de productos: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> getProductCount() async {
    try {
      final productosModel = await localDataSource.getProductos();
      return Right(productosModel.length);
    } catch (e) {
      return Left(ServerFailure(message: 'Error al obtener conteo de productos: $e'));
    }
  }
}
  