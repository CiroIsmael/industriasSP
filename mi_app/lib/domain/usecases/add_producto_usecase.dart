// add_producto_usecase.dart
import 'package:dartz/dartz.dart';

import '../entities/producto_entity.dart';
import '../repositories/producto_repository.dart';
import '../../core/error/failures.dart';

/// Caso de uso para agregar un nuevo producto
/// 
/// Encapsula la lógica de negocio para la creación de productos
/// y maneja los posibles errores que puedan ocurrir.
class AddProductoUseCase {
  final ProductoRepository _repository;

  AddProductoUseCase(this._repository);

  /// Ejecuta el caso de uso para agregar un producto
  /// 
  /// [producto]: El producto a agregar (sin ID, se generará automáticamente)
  /// 
  /// Retorna [Right(ProductoEntity)] con el producto creado y ID asignado
  /// Retorna [Left(Failure)] si ocurre algún error durante la operación
  Future<Either<Failure, ProductoEntity>> execute(ProductoEntity producto) async {
    try {
      // Validar datos básicos del producto antes de agregar
      if (producto.nombre.isEmpty) {
        return Left(ValidationFailure(message: 'El nombre del producto no puede estar vacío'));
      }

      if (producto.descripcion.isEmpty) {
        return Left(ValidationFailure(message: 'La descripción del producto no puede estar vacía'));
      }

      if (producto.estado.isEmpty) {
        return Left(ValidationFailure(message: 'El estado del producto no puede estar vacío'));
      }

      // Llamar al repositorio para agregar el producto
      final result = await _repository.addProducto(producto);
      
      return result.fold(
        (failure) => Left(failure),
        (productoCreado) => Right(productoCreado),
      );
    } catch (e, stackTrace) {
      return Left(UnexpectedFailure(
        message: 'Error inesperado al agregar producto: ${e.toString()}',
        stackTrace: stackTrace,
      ));
    }
  }
}