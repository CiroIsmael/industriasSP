// get_producto_by_id_usecase.dart
import 'package:dartz/dartz.dart';

import '../entities/producto_entity.dart';
import '../repositories/producto_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para obtener un producto por su ID
/// 
/// Encapsula la lógica de negocio para la obtención de productos
/// y maneja los posibles errores que puedan ocurrir.
class GetProductoByIdUseCase {
  final ProductoRepository _repository;

  GetProductoByIdUseCase(this._repository);

  /// Ejecuta el caso de uso para obtener un producto por ID
  /// 
  /// [id]: El ID del producto a obtener
  /// 
  /// Retorna [Right(ProductoEntity)] con el producto encontrado
  /// Retorna [Left(Failure)] si ocurre algún error durante la operación
  Future<Either<Failure, ProductoEntity>> execute(String id) async {
    try {
      // Validar que el ID no esté vacío
      if (id.isEmpty) {
        return Left(ValidationFailure(message: 'El ID del producto no puede estar vacío'));
      }

      return await _repository.getProductoById(id);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al obtener producto: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}