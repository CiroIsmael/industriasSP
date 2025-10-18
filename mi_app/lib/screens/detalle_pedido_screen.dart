import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/entities/pedido_entity.dart';
import '../l10n/app_localizations.dart';
import '../providers/pedido_provider.dart';
import '../routes/app_routes.dart';

import '../widgets/custom_bottom_navbar.dart';

class DetallePedidoScreen extends StatefulWidget {
  final String pedidoId;

  const DetallePedidoScreen({super.key, required this.pedidoId});

  @override
  State<DetallePedidoScreen> createState() => _DetallePedidoScreenState();
}

class _DetallePedidoScreenState extends State<DetallePedidoScreen> {
  bool _mostrarHistorial = false;

  @override
  void initState() {
    super.initState();
    // Cargar datos del pedido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PedidoProvider>(context, listen: false)
          .cargarPedido(widget.pedidoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${locales.pedidoTitle} ${widget.pedidoId}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Volver',
        ),
        actions: const [
          _PrintButton(),
          _PedidoMenuButton(),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).scaffoldBackgroundColor,
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: Consumer<PedidoProvider>(
          builder: (context, pedidoProvider, child) {
            if (pedidoProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (pedidoProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${locales.error}: ${pedidoProvider.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => pedidoProvider.cargarPedido(widget.pedidoId),
                      child: Text(locales.reintentar),
                    ),
                  ],
                ),
              );
            }

            final pedido = pedidoProvider.pedidoActual;
            if (pedido == null) {
              return Center(child: Text('Pedido no encontrado'));
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProductoCard(pedido: pedido),
                  const SizedBox(height: 16),
                  _ClienteCard(pedido: pedido),
                  const SizedBox(height: 16),
                  _EnvioCard(pedido: pedido),
                  const SizedBox(height: 16),
                  _EstadoCard(
                    pedido: pedido,
                    mostrarHistorial: _mostrarHistorial,
                    onToggleHistorial: () {
                      setState(() {
                        _mostrarHistorial = !_mostrarHistorial;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  _ActionButtons(pedidoId: widget.pedidoId),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(currentIndex: 1),
    );
  }
}

// Widgets auxiliares para mejorar la legibilidad

class _PrintButton extends StatelessWidget {
  const _PrintButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.print),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imprimiendo detalles del pedido...')),
        );
      },
      tooltip: 'Imprimir',
    );
  }
}

class _PedidoMenuButton extends StatelessWidget {
  const _PedidoMenuButton();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'cancelar') {
          _mostrarDialogoCancelar(context);
        } else if (value == 'editar') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Funcionalidad no disponible')),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'editar',
          child: Row(
            children: [
              Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text('Editar Pedido'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'cancelar',
          child: Row(
            children: [
              const Icon(Icons.cancel, color: Colors.red),
              const SizedBox(width: 8),
              Text('Cancelar Pedido', 
                   style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _mostrarDialogoCancelar(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancelar Pedido'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Está seguro de que desea cancelar este pedido?'),
            const SizedBox(height: 16),
            Text('Esta acción no se puede deshacer.', 
                 style: const TextStyle(color: Colors.red)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Mantener Pedido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pedido cancelado exitosamente'),
                  backgroundColor: Colors.red,
                ),
              );
              Navigator.pushReplacementNamed(context, AppRoutes.pedidos);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Sí, Cancelar'),
          ),
        ],
      ),
    );
  }
}

class _ProductoCard extends StatelessWidget {
  final PedidoEntity pedido;

  const _ProductoCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                pedido.imagenProducto ?? 'assets/images/default_product.png',
                height: 120,
                width: 120,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              pedido.producto ?? 'Producto sin nombre',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getColorForEstado(pedido.estado),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                pedido.estado,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildInfoChip(
                  context, 
                  Icons.shopping_cart, 
                  'Cantidad: ${pedido.productos.fold(0, (sum, producto) => sum + producto.cantidad)}'
                ),
                const SizedBox(width: 16),
                _buildInfoChip(
                  context, 
                  Icons.calendar_today, 
                  'Entrega: ${pedido.fechaEntrega}'
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Color _getColorForEstado(String estado) {
    // Usar valores fijos en lugar de localizados para evitar dependencia de context
    if (estado == 'Pendiente' || estado == 'Pending') return Colors.orange;
    if (estado == 'En Proceso' || estado == 'In Process') return Colors.blue;
    if (estado == 'Enviado' || estado == 'Shipped') return Colors.purple;
    if (estado == 'Entregado' || estado == 'Delivered') return Colors.green;
    if (estado == 'Cancelado' || estado == 'Cancelled') return Colors.red;
    
    return Colors.grey;
  }
}

class _ClienteCard extends StatelessWidget {
  final PedidoEntity pedido;

  const _ClienteCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Cliente',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.business, color: Colors.white),
              ),
              title: Text(pedido.clienteNombre, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Cliente Corporativo'),
              trailing: IconButton(
                icon: const Icon(Icons.phone),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Llamando a ${pedido.clienteNombre}...')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnvioCard extends StatelessWidget {
  final PedidoEntity pedido;

  const _EnvioCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de Envío',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _buildInfoRow('Empresa de Transporte', pedido.transporte ?? 'N/A'),
            _buildInfoRow('Guía de Remisión', pedido.guiaRemision ?? 'N/A'),
            _buildInfoRow('Fecha Estimada', pedido.fechaEntrega ?? 'N/A'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Rastreando envío...')),
                );
              },
              icon: const Icon(Icons.location_on),
              label: Text('Rastrear Envío'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _EstadoCard extends StatelessWidget {
  final PedidoEntity pedido;
  final bool mostrarHistorial;
  final VoidCallback onToggleHistorial;

  const _EstadoCard({
    required this.pedido,
    required this.mostrarHistorial,
    required this.onToggleHistorial,
  });

  @override
  Widget build(BuildContext context) {
    final estados = [
      'Pendiente',
      'En Proceso',
      'Enviado',
      'Entregado',
    ];

    final estadoActual = estados.indexOf(pedido.estado);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estado del Pedido',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  icon: Icon(
                    mostrarHistorial ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 20,
                  ),
                  label: Text(mostrarHistorial 
                      ? 'Ocultar Historial' 
                      : 'Ver Historial'),
                  onPressed: onToggleHistorial,
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              children: List.generate(estados.length * 2 - 1, (index) {
                if (index.isEven) {
                  final stepIndex = index ~/ 2;
                  return _buildStatusStep(
                    context,
                    estados[stepIndex],
                    stepIndex <= estadoActual,
                    stepIndex == estadoActual,
                  );
                } else {
                  final lineIndex = index ~/ 2;
                  return _buildStatusLine(context, lineIndex < estadoActual);
                }
              }),
            ),
            if (mostrarHistorial) ...[  
              const SizedBox(height: 24),
              Text(
                'Historial de Estados',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...pedido.historialEstados.map((estado) => _buildHistorialItem(context, estado['descripcion']?.toString() ?? estado.toString())),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStep(BuildContext context, String title, bool isActive, bool isCurrent) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive 
                  ? (isCurrent ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary)
                  : Colors.grey.shade300,
              border: isCurrent 
                  ? Border.all(color: Theme.of(context).colorScheme.secondary, width: 3)
                  : null,
            ),
            child: Icon(
              isActive ? Icons.check : Icons.circle,
              color: isActive ? Colors.white : Colors.transparent,
              size: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isActive 
                  ? (isCurrent ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary)
                  : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusLine(BuildContext context, bool isActive) {
    return Expanded(
      child: Container(
        height: 3,
        color: isActive ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildHistorialItem(BuildContext context, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(top: 5, right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final String pedidoId;

  const _ActionButtons({required this.pedidoId});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Contactando cliente...')),
              );
            },
            icon: const Icon(Icons.message),
            label: Text('Contactar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.nuevoPedido);
            },
            icon: const Icon(Icons.add),
            label: Text('Nuevo Pedido'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ),
      ],
    );
  }
}