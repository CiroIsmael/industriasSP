import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NuevoPedidoScreen extends StatefulWidget {
  const NuevoPedidoScreen({super.key});

  @override
  _NuevoPedidoScreenState createState() => _NuevoPedidoScreenState();
}

class _NuevoPedidoScreenState extends State<NuevoPedidoScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProducto;
  int _cantidad = 1;
  String? _selectedCliente;
  String _estado = 'Pendiente';
  DateTime _fechaEntrega = DateTime.now().add(Duration(days: 7));
  bool _envioUrgente = false;
  String? _comentarios;
  
  final List<String> _productos = [
    'Refrigerador industrial',
    'Cocina industrial',
    'Lavadero industrial',
    'Horno industrial',
    'Campana extractora'
  ];
  
  final List<String> _clientes = [
    'Cocinas del Norte S.A.',
    'Restaurante El Gourmet',
    'Hotel Las Palmas',
    'Cafetería Central',
    'Fábrica Acero S.A.'
  ];
  
  final List<String> _estados = [
    'Pendiente',
    'En proceso',
    'Enviado',
    'Entregado',
    'Cancelado'
  ];

  @override
  void initState() {
    super.initState();
    _selectedProducto = _productos[0];
    _selectedCliente = _clientes[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NUEVO PEDIDO',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              // Mostrar ayuda
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Ayuda - Nuevo Pedido'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• Complete todos los campos obligatorios marcados con *'),
                      SizedBox(height: 8),
                      Text('• Seleccione un producto del catálogo'),
                      SizedBox(height: 8),
                      Text('• Indique la cantidad deseada'),
                      SizedBox(height: 8),
                      Text('• Seleccione el cliente'),
                      SizedBox(height: 8),
                      Text('• Puede añadir comentarios adicionales si lo desea'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Entendido'),
                    ),
                  ],
                ),
              );
            },
          ),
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
            stops: [0.0, 0.3],
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Información del Producto',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(),
                        const SizedBox(height: 16),
                        _buildLabel('Producto *'),
                        const SizedBox(height: 8),
                        _buildDropdown<String>(
                          value: _selectedProducto,
                          items: _productos.map((producto) {
                            return DropdownMenuItem<String>(
                              value: producto,
                              child: Text(producto),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedProducto = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor seleccione un producto';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Cantidad *'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline),
                              onPressed: _cantidad > 1 ? () {
                                setState(() {
                                  _cantidad--;
                                });
                              } : null,
                            ),
                            Expanded(
                              child: TextFormField(
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                initialValue: _cantidad.toString(),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                                ),
                                onChanged: (value) {
                                  final parsedValue = int.tryParse(value);
                                  if (parsedValue != null && parsedValue > 0) {
                                    setState(() {
                                      _cantidad = parsedValue;
                                    });
                                  }
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Ingrese una cantidad';
                                  }
                                  final parsedValue = int.tryParse(value);
                                  if (parsedValue == null || parsedValue < 1) {
                                    return 'La cantidad debe ser mayor a 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline),
                              onPressed: () {
                                setState(() {
                                  _cantidad++;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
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
                        Divider(),
                        const SizedBox(height: 16),
                        _buildLabel('Cliente *'),
                        const SizedBox(height: 8),
                        _buildDropdown<String>(
                          value: _selectedCliente,
                          items: _clientes.map((cliente) {
                            return DropdownMenuItem<String>(
                              value: cliente,
                              child: Text(cliente),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCliente = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor seleccione un cliente';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Fecha de entrega estimada'),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _fechaEntrega,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(Duration(days: 365)),
                            );
                            if (picked != null && picked != _fechaEntrega) {
                              setState(() {
                                _fechaEntrega = picked;
                              });
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_fechaEntrega.day}/${_fechaEntrega.month}/${_fechaEntrega.year}',
                                ),
                                Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Detalles adicionales',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(),
                        const SizedBox(height: 16),
                        _buildLabel('Estado'),
                        const SizedBox(height: 8),
                        _buildDropdown<String>(
                          value: _estado,
                          items: _estados.map((estado) {
                            return DropdownMenuItem<String>(
                              value: estado,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _getColorForEstado(estado),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(estado),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _estado = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: Text('Envío urgente'),
                          subtitle: Text('Prioridad en la entrega (costo adicional)'),
                          value: _envioUrgente,
                          activeThumbColor: Theme.of(context).colorScheme.primary,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (value) {
                            setState(() {
                              _envioUrgente = value;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Comentarios'),
                        const SizedBox(height: 8),
                        TextFormField(
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Añadir comentarios o instrucciones especiales',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (value) {
                            _comentarios = value;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Mostrar diálogo de confirmación
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Confirmar pedido'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Producto: $_selectedProducto'),
                              Text('Cantidad: $_cantidad'),
                              Text('Cliente: $_selectedCliente'),
                              Text('Estado: $_estado'),
                              Text('Fecha de entrega: ${_fechaEntrega.day}/${_fechaEntrega.month}/${_fechaEntrega.year}'),
                              Text('Envío urgente: ${_envioUrgente ? "Sí" : "No"}'),
                              if (_comentarios != null && _comentarios!.isNotEmpty)
                                Text('Comentarios: $_comentarios'),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Cancelar'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                // Simular creación de pedido
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Pedido creado con éxito'),
                                    backgroundColor: Colors.green,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                                // Navegar a la pantalla de detalle del pedido
                                context.go('/detalle-pedido/1');
                              },
                              child: Text('Confirmar'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: Icon(Icons.shopping_cart),
                  label: Text(
                    'CREAR PEDIDO',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Productos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Pedidos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Clientes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Panel',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              // Ya estamos en Pedidos
              break;
            case 2:
              // Navegar a Clientes (no implementado aún)
              break;
            case 3:
              context.go('/panel-control');
              break;
          }
        },
      ),
    );
  }
  
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(fontWeight: FontWeight.bold),
    );
  }
  
  Widget _buildDropdown<T>({required T? value, required List<DropdownMenuItem<T>> items, required Function(T?) onChanged, String? Function(T?)? validator}) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: items,
      onChanged: onChanged,
      validator: validator,
    );
  }
  
  Color _getColorForEstado(String estado) {
    switch (estado) {
      case 'Pendiente':
        return Colors.orange;
      case 'En proceso':
        return Colors.blue;
      case 'Enviado':
        return Colors.purple;
      case 'Entregado':
        return Colors.green;
      case 'Cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}