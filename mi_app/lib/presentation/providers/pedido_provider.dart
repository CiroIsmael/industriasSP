// pedido_provider.dart
import 'package:flutter/material.dart';
import '../../domain/entities/pedido_entity.dart';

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
        total: 5000.00, // S/ 1250.00 * 4.00 (tipo de cambio USD a PEN)
        estado: 'Pendiente',
        productos: [
          ProductoPedido(
            id: 'P001',
            nombre: 'Producto 1',
            cantidad: 2,
            precio: 1000.00, // S/ 250.00 * 4.00 (tipo de cambio USD a PEN)
            subtotal: 2000.00, // S/ 500.00 * 4.00 (tipo de cambio USD a PEN)
          ),
          ProductoPedido(
            id: 'P002',
            nombre: 'Producto 2',
            cantidad: 3,
            precio: 1000.00, // S/ 250.00 * 4.00 (tipo de cambio USD a PEN)
            subtotal: 3000.00, // S/ 750.00 * 4.00 (tipo de cambio USD a PEN)
          ),
        ],
        // Propiedades adicionales para detalle_pedido_screen.dart
        producto: 'Refrigerador Industrial XL-5000',
        imagenProducto: 'assets/images/producto1.jpg',
        transporte: 'Transportes Rápidos S.A.',
        guiaRemision: 'GR-2023-0012345',
        fechaEntrega: '30/05/2023',
        direccionEntrega: 'Av. Industrial 123, Zona Industrial',
        historialEstados: [
          {
            'fecha': '15/05/2023',
            'estado': 'Pendiente',
            'descripcion': 'Pedido recibido'
          },
          {
            'fecha': '16/05/2023',
            'estado': 'En proceso',
            'descripcion': 'Iniciando fabricación'
          },
          {
            'fecha': '20/05/2023',
            'estado': 'En proceso',
            'descripcion': 'Fabricación al 50%'
          },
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
        // Mantener propiedades adicionales
        producto: _pedidoActual!.producto,
        imagenProducto: _pedidoActual!.imagenProducto,
        transporte: _pedidoActual!.transporte,
        guiaRemision: _pedidoActual!.guiaRemision,
        fechaEntrega: _pedidoActual!.fechaEntrega,
        direccionEntrega: _pedidoActual!.direccionEntrega,
        historialEstados: [
          {
            'fecha': DateTime.now().toString().substring(0, 10),
            'estado': nuevoEstado,
            'descripcion': 'Estado actualizado a $nuevoEstado'
          },
          ..._pedidoActual!.historialEstados,
        ],
      );
      notifyListeners();
    }
  }
}