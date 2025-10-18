import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/producto.dart';
import '../widgets/producto_item.dart';
import '../widgets/theme_switch.dart';
import '../styles/app_styles.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  ProductosScreenState createState() => ProductosScreenState();
}

class ProductosScreenState extends State<ProductosScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  final List<Producto> productos = [
    Producto(
      id: '1',
      nombre: 'Envitera',
      descripcion: 'En revision',
      imagen: 'assets/images/imagen.png',
      estado: 'EN REVISIÓN',
      precio: 1199.96, // S/ 299.99 * 4.00 (tipo de cambio USD a PEN)
      stock: 15,
      fechaCreacion: DateTime.now().subtract(Duration(days: 5)),
      ultimaActualizacion: DateTime.now().subtract(Duration(days: 1)),
    ),
    Producto(
      id: '2',
      nombre: 'Podrigarador',
      descripcion: '5 movalo',
      imagen: 'assets/images/refrigerador.png',
      estado: 'EN PRODUCCIÓN',
      precio: 3599.96, // S/ 899.99 * 4.00 (tipo de cambio USD a PEN)
      stock: 5,
      fechaCreacion: DateTime.now().subtract(Duration(days: 10)),
      ultimaActualizacion: DateTime.now().subtract(Duration(days: 2)),
    ),
    Producto(
      id: '3',
      nombre: 'Fuera de línea',
      descripcion: 'FUERA DE LÍNEA',
      imagen: 'assets/images/lavadero.png',
      estado: '80 en cumplición',
      precio: 2399.96, // S/ 599.99 * 4.00 (tipo de cambio USD a PEN)
      stock: 0,
      fechaCreacion: DateTime.now().subtract(Duration(days: 3)),
      ultimaActualizacion: DateTime.now().subtract(Duration(hours: 12)),
    ),
    Producto(
      id: '4',
      nombre: 'Insalamlado',
      descripcion: '6 uds',
      imagen: 'assets/images/cocina.png',
      estado: 'EN PRODUCCIÓN',
      precio: 5199.96, // S/ 1299.99 * 4.00 (tipo de cambio USD a PEN)
      stock: 6,
      fechaCreacion: DateTime.now().subtract(Duration(days: 7)),
      ultimaActualizacion: DateTime.now().subtract(Duration(days: 1)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Producto> get _filteredProductos {
    if (_searchQuery.isEmpty) {
      return productos;
    }
    return productos.where((producto) {
      return producto.nombre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             producto.descripcion.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'PRODUCTOS',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppStyles.primaryColor, AppStyles.accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          // Botón de cambio de tema
          ThemeSwitch(),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Mostrar notificaciones
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('No hay notificaciones nuevas')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              // Mostrar perfil o cerrar sesión
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Opciones de cuenta'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: Icon(Icons.person),
                        title: Text('Ver perfil'),
                        onTap: () {
                          Navigator.pop(context);
                          // Implementar navegación al perfil
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.settings),
                        title: Text('Configuración'),
                        onTap: () {
                          Navigator.pop(context);
                          // Implementar navegación a configuración
                        },
                      ),
                      Divider(),
                      ListTile(
                        leading: Icon(Icons.logout, color: Colors.red),
                        title: Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/login');
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Todos'),
            Tab(text: 'En Producción'),
            Tab(text: 'En Revisión'),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppStyles.primaryColor, AppStyles.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppStyles.lightColor,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: AppStyles.primaryColor,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Admin',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    'admin@empresa.com',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                context.go('/panel-control');
              },
            ),
            ListTile(
              leading: Icon(Icons.inventory),
              title: Text('Productos'),
              selected: true,
              selectedTileColor: AppStyles.lightColor,
              selectedColor: AppStyles.primaryColor,
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.shopping_cart),
              title: Text('Pedidos'),
              onTap: () {
                Navigator.pop(context);
                context.go('/nuevo-pedido');
              },
            ),
            ListTile(
              leading: Icon(Icons.people),
              title: Text('Clientes'),
              onTap: () {
                Navigator.pop(context);
                // Implementar navegación a clientes
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Configuración'),
              onTap: () {
                Navigator.pop(context);
                // Implementar navegación a configuración
              },
            ),
            ListTile(
              leading: Icon(Icons.help),
              title: Text('Ayuda'),
              onTap: () {
                Navigator.pop(context);
                // Implementar navegación a ayuda
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: AppStyles.errorColor),
              title: Text('Cerrar sesión', style: TextStyle(color: AppStyles.errorColor)),
              onTap: () {
                Navigator.pop(context);
                context.go('/login');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppStyles.primaryColor, AppStyles.accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar productos',
                hintStyle: TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppStyles.lightColor.withOpacity(0.3),
                contentPadding: EdgeInsets.symmetric(vertical: 0),
              ),
              style: TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Todos los productos
                _buildProductList(_filteredProductos),
                // En Producción
                _buildProductList(_filteredProductos.where(
                  (p) => p.estado.contains('PRODUCCIÓN')).toList()),
                // En Revisión
                _buildProductList(_filteredProductos.where(
                  (p) => p.estado.contains('REVISIÓN')).toList()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Mostrar diálogo para añadir nuevo producto
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Nuevo Producto'),
              content: Text('Funcionalidad para añadir nuevo producto'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Añadir'),
                ),
              ],
            ),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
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
              // Ya estamos en Productos
              break;
            case 1:
              context.go('/nuevo-pedido');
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

  Widget _buildProductList(List<Producto> productos) {
    if (productos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No se encontraron productos',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        // Simular recarga de datos
        await Future.delayed(Duration(seconds: 1));
        setState(() {});
      },
      child: ListView.builder(
        padding: EdgeInsets.all(8),
        itemCount: productos.length,
        itemBuilder: (context, index) {
          return ProductoItem(producto: productos[index]);
        },
      ),
    );
  }
}