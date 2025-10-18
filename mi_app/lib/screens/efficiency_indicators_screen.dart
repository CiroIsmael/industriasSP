import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/efficiency_provider.dart';
import '../models/efficiency_model.dart';


class EfficiencyIndicatorsScreen extends StatefulWidget {
  const EfficiencyIndicatorsScreen({super.key});

  @override
  State<EfficiencyIndicatorsScreen> createState() => _EfficiencyIndicatorsScreenState();
}

class _EfficiencyIndicatorsScreenState extends State<EfficiencyIndicatorsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;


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
        title: const Text('Indicadores de Eficiencia'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<EfficiencyProvider>(context, listen: false).refreshData();
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'config') {
                _showConfigurationDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'config',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Configuración'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Por Área', icon: Icon(Icons.business)),
            Tab(text: 'Por Máquina', icon: Icon(Icons.precision_manufacturing)),
            Tab(text: 'Alertas', icon: Icon(Icons.warning)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAreaEfficiencyTab(),
          _buildMachineEfficiencyTab(),
          _buildAlertsTab(),
        ],
      ),
    );
  }

  Widget _buildAreaEfficiencyTab() {
    return Consumer<EfficiencyProvider>(
      builder: (context, efficiencyProvider, child) {
        if (efficiencyProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final areaIndicators = efficiencyProvider.areaIndicators;
        
        return RefreshIndicator(
          onRefresh: () async {
            await efficiencyProvider.refreshData();
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: areaIndicators.length,
            itemBuilder: (context, index) {
              final indicator = areaIndicators[index];
              return _buildIndicatorCard(indicator);
            },
          ),
        );
      },
    );
  }

  Widget _buildMachineEfficiencyTab() {
    return Consumer<EfficiencyProvider>(
      builder: (context, efficiencyProvider, child) {
        if (efficiencyProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final machineIndicators = efficiencyProvider.machineIndicators;
        
        return RefreshIndicator(
          onRefresh: () async {
            await efficiencyProvider.refreshData();
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: machineIndicators.length,
            itemBuilder: (context, index) {
              final indicator = machineIndicators[index];
              return _buildIndicatorCard(indicator);
            },
          ),
        );
      },
    );
  }

  Widget _buildAlertsTab() {
    return Consumer<EfficiencyProvider>(
      builder: (context, efficiencyProvider, child) {
        if (efficiencyProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final alerts = efficiencyProvider.alerts;
        
        if (alerts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text(
                  'No hay alertas activas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                Text(
                  'Todos los indicadores están funcionando correctamente',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${efficiencyProvider.unreadAlerts.length} alertas sin leer',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      efficiencyProvider.markAllAlertsAsRead();
                    },
                    child: const Text('Marcar todas como leídas'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await efficiencyProvider.refreshData();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    return _buildAlertCard(alert, efficiencyProvider);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIndicatorCard(EfficiencyIndicator indicator) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        indicator.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (indicator.description != null)
                        Text(
                          indicator.description!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: indicator.alertLevel.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: indicator.alertLevel.color),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        indicator.alertLevel.icon,
                        size: 16,
                        color: indicator.alertLevel.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        indicator.alertLevel.displayName,
                        style: TextStyle(
                          color: indicator.alertLevel.color,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Actual',
                    '${indicator.currentValue.toStringAsFixed(1)}${indicator.unit}',
                    indicator.isAboveTarget ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Objetivo',
                    '${indicator.targetValue.toStringAsFixed(1)}${indicator.unit}',
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Eficiencia',
                    indicator.efficiencyPercentage,
                    indicator.isAboveTarget ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: _buildEfficiencyChart(indicator),
            ),
            const SizedBox(height: 8),
            Text(
              'Última actualización: ${_formatDateTime(indicator.lastUpdated)}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEfficiencyChart(EfficiencyIndicator indicator) {
    final spots = indicator.history.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: indicator.alertLevel.color,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: indicator.alertLevel.color.withValues(alpha: 0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(1)}${indicator.unit}',
                  const TextStyle(color: Colors.white),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(EfficiencyAlert alert, EfficiencyProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: alert.isRead ? 1 : 3,
      color: alert.isRead ? null : alert.level.color.withValues(alpha: 0.05),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: alert.level.color.withValues(alpha: 0.1),
          child: Icon(
            alert.level.icon,
            color: alert.level.color,
            size: 20,
          ),
        ),
        title: Text(
          alert.indicatorName,
          style: TextStyle(
            fontWeight: alert.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(alert.message),
            const SizedBox(height: 4),
            Text(
              _formatDateTime(alert.timestamp),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            if (alert.actionRequired != null) ...[
              const SizedBox(height: 4),
              Text(
                'Acción requerida: ${alert.actionRequired}',
                style: TextStyle(
                  color: alert.level.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'mark_read':
                provider.markAlertAsRead(alert.id);
                break;
              case 'dismiss':
                provider.dismissAlert(alert.id);
                break;
            }
          },
          itemBuilder: (context) => [
            if (!alert.isRead)
              const PopupMenuItem(
                value: 'mark_read',
                child: Row(
                  children: [
                    Icon(Icons.mark_email_read),
                    SizedBox(width: 8),
                    Text('Marcar como leída'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'dismiss',
              child: Row(
                children: [
                  Icon(Icons.delete),
                  SizedBox(width: 8),
                  Text('Descartar'),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          if (!alert.isRead) {
            provider.markAlertAsRead(alert.id);
          }
        },
      ),
    );
  }

  void _showConfigurationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración de Alertas'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Configuración de umbrales y notificaciones'),
            SizedBox(height: 16),
            Text('Esta funcionalidad estará disponible próximamente.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Hace un momento';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours}h';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}