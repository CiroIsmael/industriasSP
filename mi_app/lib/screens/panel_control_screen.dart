import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/chart_bar.dart';
import '../styles/app_styles.dart';
import 'dart:math' as math;

class PanelControlScreen extends StatefulWidget {
  const PanelControlScreen({super.key});

  @override
  _PanelControlScreenState createState() => _PanelControlScreenState();
}

class _PanelControlScreenState extends State<PanelControlScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Map<String, dynamic>> _meses = [
    {'nombre': 'Sep', 'valor': 10, 'max': 10},
    {'nombre': 'Oct', 'valor': 6, 'max': 10},
    {'nombre': 'Nov', 'valor': 4, 'max': 10},
  ];
  
  final List<Map<String, dynamic>> _productos = [
    {'nombre': 'Refrigerador Frost', 'imagen': 'assets/images/refrigerador.png', 'unidades': 32, 'tendencia': 'up', 'precio': 'S/ 1,899.00'},
    {'nombre': 'Cocina Industrial', 'imagen': 'assets/images/cocina.png', 'unidades': 28, 'tendencia': 'up', 'precio': 'S/ 1,250.00'},
    {'nombre': 'Lavadero Inox', 'imagen': 'assets/images/lavadero.png', 'unidades': 15, 'tendencia': 'down', 'precio': 'S/ 850.00'},
    {'nombre': 'Congelador Vertical', 'imagen': 'assets/images/refrigerador.png', 'unidades': 20, 'tendencia': 'up', 'precio': 'S/ 2,150.00'},
    {'nombre': 'Horno Industrial', 'imagen': 'assets/images/cocina.png', 'unidades': 12, 'tendencia': 'up', 'precio': 'S/ 3,500.00'},
  ];
  
  final List<Map<String, dynamic>> _indicadores = [
    {'titulo': 'Tiempo promedio', 'valor': '8 h', 'icono': Icons.timer, 'color': Colors.blue},
    {'titulo': 'Satisfacción', 'valor': '96%', 'icono': Icons.thumb_up, 'color': Colors.green},
    {'titulo': 'Entregas a tiempo', 'valor': '92%', 'icono': Icons.local_shipping, 'color': Colors.orange},
    {'titulo': 'Ventas mensuales', 'valor': 'S/ 125K', 'icono': Icons.attach_money, 'color': Colors.purple},
  ];
  
  bool _mostrarDatosSemanales = false;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PANEL DE CONTROL - PERÚ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Actualizando datos...')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              _mostrarNotificaciones();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'RESUMEN'),
            Tab(text: 'VENTAS'),
            Tab(text: 'PRODUCCIÓN'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppStyles.lightColor.withOpacity(0.1),
            AppStyles.surfaceColor,
            ],
            stops: [0.0, 0.4],
          ),
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildResumenTab(),
            _buildVentasTab(),
            _buildProduccionTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarDialogoReporte();
        },
        backgroundColor: AppStyles.accentColor,
        tooltip: 'Generar reporte',
        child: Icon(Icons.summarize),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        selectedItemColor: AppStyles.primaryColor,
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
              context.go('/nuevo-pedido');
              break;
            case 2:
              // Navegar a Clientes (no implementado aún)
              break;
            case 3:
              // Ya estamos en Panel de Control
              break;
          }
        },
      ),
    );
  }
  
  Widget _buildResumenTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Resumen General', Icons.analytics),
          const SizedBox(height: 16),
          _buildResumenCards(),
          const SizedBox(height: 16),
          _buildDashboardButton(),
          const SizedBox(height: 16),
          _buildProjectsButton(),
          const SizedBox(height: 24),
          _buildSectionHeader('Pedidos por mes', Icons.calendar_today),
          const SizedBox(height: 8),
          _buildPeriodToggle(),
          const SizedBox(height: 16),
          Container(
            height: 250,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ventas mensuales - Perú',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppStyles.accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'S/ 200K total',
                        style: TextStyle(color: AppStyles.accentColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: _meses.map((mes) => Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: ChartBar(
                          label: mes['nombre'],
                          value: mes['valor'].toDouble(),
                          maxValue: mes['max'].toDouble(),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Productos más vendidos', Icons.trending_up),
          const SizedBox(height: 16),
          ..._productos.map((producto) => _buildProductoCard(producto)),
          const SizedBox(height: 24),
          _buildSectionHeader('Indicadores clave', Icons.speed),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _indicadores.map((indicador) => _buildIndicador(
              indicador['titulo'],
              indicador['valor'],
              indicador['icono'],
              indicador['color'],
            )).toList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildVentasTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Ventas por categoría', Icons.category),
          const SizedBox(height: 16),
          _buildPieChart(),
          const SizedBox(height: 24),
          _buildSectionHeader('Ventas recientes', Icons.receipt_long),
          const SizedBox(height: 16),
          _buildVentaReciente('Aceros Arequipa S.A.', '15/05/2023', 'S/ 125,000', Colors.green),
          _buildVentaReciente('Industrias del Cuzco', '12/05/2023', 'S/ 87,500', Colors.green),
          _buildVentaReciente('Cocinas Lima', '10/05/2023', 'S/ 53,000', Colors.green),
          _buildVentaReciente('Electrodomésticos Perú S.A.C.', '05/05/2023', 'S/ 158,000', Colors.green),
          _buildVentaReciente('Hoteles Machu Picchu', '01/05/2023', 'S/ 210,000', Colors.green),
        ],
      ),
    );
  }
  
  Widget _buildProduccionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Estado de producción', Icons.precision_manufacturing),
          const SizedBox(height: 16),
          _buildProduccionCard('En cola', 12, Colors.orange),
          _buildProduccionCard('En proceso', 8, Colors.blue),
          _buildProduccionCard('Completados hoy', 15, Colors.green),
          const SizedBox(height: 24),
          _buildSectionHeader('Eficiencia de producción', Icons.trending_up),
          const SizedBox(height: 16),
          _buildEficienciaCard(),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppStyles.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppStyles.primaryColor, size: 20),
        ),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: AppStyles.primaryColor,
          ),
        ),
      ],
    );
  }
  
  Widget _buildResumenCards() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            'Pedidos Totales',
            '124',
            Icons.shopping_cart,
            AppStyles.primaryColor,
            '+12% vs mes anterior',
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildInfoCard(
            'Ingresos',
            'S/ 458K',
            Icons.attach_money,
            AppStyles.accentColor,
            '+8% vs mes anterior',
          ),
        ),
      ],
    );
  }
  
  Widget _buildInfoCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: Colors.grey[700], fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withValues(alpha: 0.7),
                          color,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppStyles.accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  subtitle,
                  style: TextStyle(color: AppStyles.accentColor, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPeriodToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: Text('Mensual'),
          selected: !_mostrarDatosSemanales,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _mostrarDatosSemanales = false;
              });
            }
          },
          selectedColor: AppStyles.primaryColor.withOpacity(0.2),
          labelStyle: TextStyle(
            color: !_mostrarDatosSemanales 
                ? AppStyles.primaryColor 
                : Colors.grey,
            fontWeight: !_mostrarDatosSemanales ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        SizedBox(width: 16),
        ChoiceChip(
          label: Text('Semanal'),
          selected: _mostrarDatosSemanales,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _mostrarDatosSemanales = true;
              });
            }
          },
          selectedColor: AppStyles.primaryColor.withOpacity(0.2),
          labelStyle: TextStyle(
            color: _mostrarDatosSemanales 
                ? AppStyles.primaryColor 
                : Colors.grey,
            fontWeight: _mostrarDatosSemanales ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildProductoCard(Map<String, dynamic> producto) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            // Imagen del producto
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppStyles.lightColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(producto['imagen'], width: 50, height: 50),
            ),
            SizedBox(width: 16),
            // Información del producto
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto['nombre'],
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.inventory, size: 16, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(
                        '${producto['unidades']} unidades',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    producto['precio'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppStyles.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            // Tendencia
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: producto['tendencia'] == 'up' ? AppStyles.accentColor.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    producto['tendencia'] == 'up' ? Icons.trending_up : Icons.trending_down,
                    color: producto['tendencia'] == 'up' ? AppStyles.accentColor : Colors.red,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    producto['tendencia'] == 'up' ? '+12%' : '-5%',
                    style: TextStyle(
                      color: producto['tendencia'] == 'up' ? AppStyles.accentColor : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicador(String title, String value, IconData icon, Color color) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
      ),
      child: Column(
        children: [
          // Icono con efecto de gradiente
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.7),
                  color,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, size: 28, color: Colors.white),
          ),
          const SizedBox(height: 16),
          // Valor con estilo mejorado
          Text(
            value,
            style: TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 8),
          // Título con estilo mejorado
          Text(
            title,
            style: TextStyle(
              fontSize: 13, 
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildPieChart() {
    return Container(
      height: 250,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: CustomPaint(
              size: Size(150, 150),
              painter: PieChartPainter(),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem('Refrigeradores', AppStyles.primaryColor, '35%'),
                SizedBox(height: 12),
                _buildLegendItem('Cocinas', AppStyles.accentColor, '25%'),
                SizedBox(height: 12),
                _buildLegendItem('Lavaderos', AppStyles.lightBlue, '20%'),
                SizedBox(height: 12),
                _buildLegendItem('Hornos', AppStyles.lightColor, '15%'),
                SizedBox(height: 12),
                _buildLegendItem('Otros', Colors.red, '5%'),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLegendItem(String label, Color color, String percentage) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12),
          ),
        ),
        Text(
          percentage,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
  
  Widget _buildVentaReciente(String cliente, String fecha, String monto, Color color) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppStyles.primaryColor,
          child: Icon(Icons.business, color: Colors.white),
        ),
        title: Text(
          cliente,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(fecha),
        trailing: Text(
          monto,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  
  Widget _buildProduccionCard(String titulo, int cantidad, Color color) {
    return Card(
      elevation: 6,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              color.withValues(alpha: 0.1),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.7),
                      color,
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(Icons.inventory_2, color: Colors.white),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Text(
                      titulo,
                      style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '$cantidad',
                        style: TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'productos',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.7),
                      color,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ver detalles de $titulo')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEficienciaCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.blue.withValues(alpha: 0.05),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Eficiencia Semanal - Perú',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Text(
                      '92%',
                      style: TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              LinearProgressIndicator(
                value: 0.92,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                minHeight: 12,
                borderRadius: BorderRadius.circular(10),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildEficienciaItem('Tiempo medio', '2.3 horas', Icons.timer),
                  _buildEficienciaItem('Defectos', '0.5%', Icons.error_outline),
                  _buildEficienciaItem('Capacidad', '85%', Icons.speed),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEficienciaItem(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
  
  void _mostrarNotificaciones() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Notificaciones'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView(
            children: [
              _buildNotificacionItem(
                'Pedido #0372 en proceso',
                'El pedido ha entrado en fase de producción',
                '10:30 AM',
                Icons.shopping_cart,
                Colors.blue,
              ),
              _buildNotificacionItem(
                'Stock bajo: Refrigeradores',
                'El inventario está por debajo del mínimo',
                'Ayer',
                Icons.warning,
                Colors.orange,
              ),
              _buildNotificacionItem(
                'Mantenimiento programado',
                'Línea de producción 2 - 28/05/2023',
                'Ayer',
                Icons.build,
                Colors.purple,
              ),
              _buildNotificacionItem(
                'Meta mensual alcanzada',
                'Se ha alcanzado el 100% de la meta de ventas',
                '25/05/2023',
                Icons.emoji_events,
                Colors.green,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Todas las notificaciones marcadas como leídas')),
              );
            },
            child: Text('Marcar todas como leídas'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildNotificacionItem(String titulo, String descripcion, String tiempo, IconData icono, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.7),
                color,
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icono, color: Colors.white, size: 22),
        ),
        title: Text(
          titulo,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              descripcion,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            SizedBox(height: 6),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                tiempo,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.arrow_forward_ios, size: 16, color: color),
          onPressed: () {
            // Acción al presionar
          },
        ),
      ),
    );
  }
  
  void _mostrarDialogoReporte() {
    String tipoReporte = 'ventas';
    String periodo = 'mes';
    String formato = 'pdf';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.withValues(alpha: 0.7),
                    Colors.blue,
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(Icons.assessment, color: Colors.white, size: 24),
            ),
            SizedBox(width: 12),
            Text(
              'Generar Reporte - Perú',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Tipo de Reporte',
                    labelStyle: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  initialValue: tipoReporte,
                  items: [
                    DropdownMenuItem(value: 'ventas', child: Text('Reporte de ventas')),
                    DropdownMenuItem(value: 'produccion', child: Text('Reporte de producción')),
                    DropdownMenuItem(value: 'inventario', child: Text('Reporte de inventario')),
                    DropdownMenuItem(value: 'completo', child: Text('Reporte completo')),
                  ],
                  onChanged: (value) {
                    tipoReporte = value!;
                  },
                ),
              ),
              SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Periodo',
                    labelStyle: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  initialValue: periodo,
                  items: [
                    DropdownMenuItem(value: 'semana', child: Text('Última semana')),
                    DropdownMenuItem(value: 'mes', child: Text('Último mes')),
                    DropdownMenuItem(value: 'trimestre', child: Text('Último trimestre')),
                    DropdownMenuItem(value: 'anio', child: Text('Último año')),
                  ],
                  onChanged: (value) {
                    periodo = value!;
                  },
                ),
              ),
              SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Formato',
                    labelStyle: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  initialValue: formato,
                  items: [
                    DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                    DropdownMenuItem(value: 'excel', child: Text('Excel')),
                    DropdownMenuItem(value: 'csv', child: Text('CSV')),
                  ],
                  onChanged: (value) {
                    formato = value!;
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey[700],
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Text('Cancelar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue[600]!,
                  Colors.blue[800]!,
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Generando reporte de $tipoReporte en formato $formato'),
                    backgroundColor: Colors.blue[700],
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.file_download, size: 18),
                  SizedBox(width: 8),
                  Text('Generar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue[600]!,
            Colors.blue[800]!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          context.go('/dashboard');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dashboard, size: 24),
            SizedBox(width: 12),
            Text(
              'Ver Dashboard de KPIs',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple[600]!,
            Colors.purple[800]!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          context.go('/projects');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 24),
            SizedBox(width: 12),
            Text(
              'Gestión de Proyectos',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0;
    
    // Datos del gráfico para Perú
    final data = [
      {'value': 0.35, 'color': Colors.blue, 'label': 'Refrigeradores'},
      {'value': 0.25, 'color': Colors.orange, 'label': 'Cocinas'},
      {'value': 0.20, 'color': Colors.green, 'label': 'Lavaderos'},
      {'value': 0.15, 'color': Colors.purple, 'label': 'Hornos'},
      {'value': 0.05, 'color': Colors.red, 'label': 'Otros'},
    ];
    
    double startAngle = 0;
    
    // Dibujar sombra exterior
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius + 2, shadowPaint);
    
    // Dibujar segmentos
    for (var segment in data) {
      final sweepAngle = 2 * math.pi * (segment['value'] as double);
      
      // Gradiente para cada segmento
      final gradient = RadialGradient(
        center: Alignment.center,
        radius: 0.8,
        colors: [
          (segment['color'] as Color).withValues(alpha: 0.8),
          segment['color'] as Color,
        ],
        stops: [0.0, 1.0],
      );
      
      paint.shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
      
      // Dibujar arco con un pequeño espacio entre segmentos
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.03,
        true,
        paint,
      );
      
      // Dibujar borde del segmento
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white
        ..strokeWidth = 1.5;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.03,
        true,
        strokePaint,
      );
      
      startAngle += sweepAngle;
    }
    
    // Círculo central para efecto de dona con sombra interior
    final innerShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..maskFilter = MaskFilter.blur(BlurStyle.inner, 4);
    canvas.drawCircle(center, radius * 0.55, innerShadowPaint);
    
    // Círculo central blanco
    paint.shader = null;
    paint.color = Colors.white;
    canvas.drawCircle(center, radius * 0.5, paint);
    
    // Texto central
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Ventas\nPerú',
        style: TextStyle(
          color: Colors.black87,
          fontSize: radius * 0.2,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}