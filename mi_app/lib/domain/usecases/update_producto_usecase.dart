// update_producto_usecase.dart
import 'package:dartz/dartz.dart';

import '../entities/producto_entity.dart';
import '../repositories/producto_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para actualizar un producto
/// 
/// Encapsula la lógica de negocio para la actualización de productos
/// y maneja los posibles errores que puedan ocurrir.
class UpdateProductoUseCase {
  final ProductoRepository _repository;

  UpdateProductoUseCase(this._repository);

  /// Ejecuta el caso de uso para actualizar un producto
  /// 
  /// [producto]: El producto con los datos actualizados
  /// 
  /// Retorna [Right(ProductoEntity)] con el producto actualizado
  /// Retorna [Left(Failure)] si ocurre algún error durante la operación
  Future<Either<Failure, ProductoEntity>> execute(ProductoEntity producto) async {
    try {
      // Validar datos básicos del producto antes de actualizar
      if (producto.id.isEmpty) {
        return Left(ValidationFailure(message: 'El ID del producto no puede estar vacío'));
      }

      if (producto.nombre.isEmpty) {
        return Left(ValidationFailure(message: 'El nombre del producto no puede estar vacío'));
      }

      if (producto.descripcion.isEmpty) {
        return Left(ValidationFailure(message: 'La descripción del producto no puede estar vacía'));
      }

      if (producto.estado.isEmpty) {
        return Left(ValidationFailure(message: 'El estado del producto no puede estar vacío'));
      }

      // Llamar al repositorio para actualizar el producto
      final result = await _repository.updateProducto(producto);
      
      return result.fold(
        (failure) => Left(failure),
        (productoActualizado) => Right(productoActualizado),
      );
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al actualizar producto: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}