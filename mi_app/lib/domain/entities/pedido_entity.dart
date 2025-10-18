class PedidoEntity {
  final String id;
  final String clienteId;
  final String clienteNombre;
  final DateTime fecha;
  final double total;
  final String estado;
  final List<ProductoPedido> productos;
  
  // Propiedades adicionales para detalle_pedido_screen.dart
  final String? producto;
  final String? imagenProducto;
  final String? transporte;
  final String? guiaRemision;
  final String? fechaEntrega;
  final String? direccionEntrega;
  final List<Map<String, dynamic>> historialEstados;

  PedidoEntity({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.fecha,
    required this.total,
    required this.estado,
    required this.productos,
    this.producto,
    this.imagenProducto,
    this.transporte,
    this.guiaRemision,
    this.fechaEntrega,
    this.direccionEntrega,
    this.historialEstados = const [],
  });
}

class ProductoPedido {
  final String id;
  final String nombre;
  final int cantidad;
  final double precio;
  final double subtotal;

  ProductoPedido({
    required this.id,
    required this.nombre,
    required this.cantidad,
    required this.precio,
    required this.subtotal,
  });
}