import 'package:flutter/material.dart';
import '../domain/entities/pedido_entity.dart';

class PedidoProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  PedidoEntity? _pedidoActual;

  bool get isLoading => _isLoading;
  String? get error => _error;
  PedidoEntity? get pedidoActual => _pedidoActual;

  Future<void> cargarPedido(String pedidoId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulación de carga de datos
      await Future.delayed(const Duration(seconds: 1));
      
      // Datos de ejemplo
      _pedidoActual = PedidoEntity(
        id: pedidoId,
        clienteId: 'C001',
        clienteNombre: 'Cliente Ejemplo',
        fecha: DateTime.now(),
        total: 1250.00,
        estado: 'Pendiente',
        productos: [
          ProductoPedido(
            id: 'P001',
            nombre: 'Producto 1',
            cantidad: 2,
            precio: 250.00,
            subtotal: 500.00,
          ),
          ProductoPedido(
            id: 'P002',
            nombre: 'Producto 2',
            cantidad: 3,
            precio: 250.00,
            subtotal: 750.00,
          ),
        ],
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  void actualizarEstadoPedido(String nuevoEstado) {
    if (_pedidoActual != null) {
      // En un caso real, aquí se enviaría la actualización al backend
      _pedidoActual = PedidoEntity(
        id: _pedidoActual!.id,
        clienteId: _pedidoActual!.clienteId,
        clienteNombre: _pedidoActual!.clienteNombre,
        fecha: _pedidoActual!.fecha,
        total: _pedidoActual!.total,
        estado: nuevoEstado,
        productos: _pedidoActual!.productos,
      );
      notifyListeners();
    }
  }
}