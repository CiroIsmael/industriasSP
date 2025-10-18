// delete_producto_usecase.dart
import 'package:dartz/dartz.dart';

import '../repositories/producto_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para eliminar un producto
/// 
/// Encapsula la lógica de negocio para la eliminación de productos
/// y maneja los posibles errores que puedan ocurrir.
class DeleteProductoUseCase {
  final ProductoRepository _repository;

  DeleteProductoUseCase(this._repository);

  /// Ejecuta el caso de uso para eliminar un producto
  /// 
  /// [id]: El ID del producto a eliminar
  /// 
  /// Retorna [Right(void)] si la eliminación fue exitosa
  /// Retorna [Left(Failure)] si ocurre algún error durante la operación
  Future<Either<Failure, void>> execute(String id) async {
    try {
      // Validar que el ID no esté vacío
      if (id.isEmpty) {
        return Left(ValidationFailure(message: 'El ID del producto no puede estar vacío'));
      }

      return await _repository.deleteProducto(id);
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al eliminar producto: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}