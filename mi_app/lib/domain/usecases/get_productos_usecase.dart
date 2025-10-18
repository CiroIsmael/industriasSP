// get_productos_usecase.dart
import 'package:dartz/dartz.dart';

import '../entities/producto_entity.dart';
import '../repositories/producto_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para obtener todos los productos
/// 
/// Encapsula la lógica de negocio para la obtención de productos
/// con opciones de filtrado, búsqueda y ordenamiento.
class GetProductosUseCase {
  final ProductoRepository _repository;

  GetProductosUseCase(this._repository);

  /// Ejecuta el caso de uso para obtener productos
  /// 
  /// [estadoFilter]: Filtra productos por estado
  /// [searchQuery]: Busca productos por término
  /// [sortByDate]: Ordena por fecha de creación (true: descendente)
  /// 
  /// Retorna [Right(List<ProductoEntity>)] con los productos encontrados
  /// Retorna [Left(Failure)] si ocurre algún error durante la operación
  Future<Either<Failure, List<ProductoEntity>>> execute({
    String? estadoFilter,
    String? searchQuery,
    bool sortByDate = false,
  }) async {
    try {
      return await _repository.getProductos(
        estadoFilter: estadoFilter,
        searchQuery: searchQuery,
        sortByDate: sortByDate,
      );
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al obtener productos: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}