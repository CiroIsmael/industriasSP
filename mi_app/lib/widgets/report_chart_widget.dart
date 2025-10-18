import 'package:flutter/material.dart';
import '../models/report_model.dart';

class ReportChartWidget extends StatelessWidget {
  final ReportChart chart;
  final double? height;
  final bool showTitle;

  const ReportChartWidget({
    super.key,
    required this.chart,
    this.height,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle) ...[
              Text(
                chart.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              height: height ?? 200,
              child: _buildChart(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    switch (chart.type) {
      case ChartType.bar:
        return _buildBarChart(context);
      case ChartType.line:
        return _buildLineChart(context);
      case ChartType.pie:
        return _buildPieChart(context);
      case ChartType.area:
        return _buildAreaChart(context);
      case ChartType.scatter:
        return _buildScatterChart(context);
    }
  }

  Widget _buildBarChart(BuildContext context) {
    final labels = chart.data['labels'] as List<String>? ?? [];
    final values = chart.data['values'] as List<num>? ?? [];
    final colors = chart.data['colors'] as List<String>? ?? [];
    
    if (labels.isEmpty || values.isEmpty) {
      return _buildNoDataWidget();
    }
    
    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(labels.length, (index) {
              final value = values[index].toDouble();
              final percentage = maxValue > 0 ? value / maxValue : 0.0;
              final color = _parseColor(colors.isNotEmpty ? colors[index % colors.length] : '#2196F3');
              
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Value label
                      Text(
                        value.toStringAsFixed(value % 1 == 0 ? 0 : 1),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Bar
                      Container(
                        height: (percentage * 120).clamp(2.0, 120.0),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Label
                      Text(
                        labels[index],
                        style: const TextStyle(fontSize: 10),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildLineChart(BuildContext context) {
    final labels = chart.data['labels'] as List<String>? ?? [];
    final values = chart.data['values'] as List<num>? ?? [];
    final colors = chart.data['colors'] as List<String>? ?? [];
    
    if (labels.isEmpty || values.isEmpty) {
      return _buildNoDataWidget();
    }
    
    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    final minValue = values.reduce((a, b) => a < b ? a : b).toDouble();
    final color = _parseColor(colors.isNotEmpty ? colors[0] : '#2196F3');
    
    return CustomPaint(
      size: const Size(double.infinity, 160),
      painter: LineChartPainter(
        values: values.map((v) => v.toDouble()).toList(),
        labels: labels,
        maxValue: maxValue,
        minValue: minValue,
        color: color,
      ),
    );
  }

  Widget _buildPieChart(BuildContext context) {
    final labels = chart.data['labels'] as List<String>? ?? [];
    final values = chart.data['values'] as List<num>? ?? [];
    final colors = chart.data['colors'] as List<String>? ?? [];
    
    if (labels.isEmpty || values.isEmpty) {
      return _buildNoDataWidget();
    }
    
    final total = values.fold<double>(0, (sum, value) => sum + value.toDouble());
    
    return Row(
      children: [
        // Pie Chart
        Expanded(
          flex: 2,
          child: AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: PieChartPainter(
                values: values.map((v) => v.toDouble()).toList(),
                colors: colors.map(_parseColor).toList(),
                total: total,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Legend
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(labels.length, (index) {
              final value = values[index].toDouble();
              final percentage = total > 0 ? (value / total * 100) : 0.0;
              final color = _parseColor(
                colors.isNotEmpty ? colors[index % colors.length] : '#2196F3',
              );
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labels[index],
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildAreaChart(BuildContext context) {
    // For now, use line chart as base for area chart
    return _buildLineChart(context);
  }

  Widget _buildScatterChart(BuildContext context) {
    // For now, use line chart as base for scatter chart
    return _buildLineChart(context);
  }

  Widget _buildNoDataWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text(
            'No hay datos disponibles',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      if (colorString.startsWith('#')) {
        return Color(int.parse(colorString.substring(1), radix: 16) + 0xFF000000);
      }
      return Colors.blue; // Default color
    } catch (e) {
      return Colors.blue; // Default color on error
    }
  }
}

class LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final double maxValue;
  final double minValue;
  final Color color;

  LineChartPainter({
    required this.values,
    required this.labels,
    required this.maxValue,
    required this.minValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final range = maxValue - minValue;
    final stepX = size.width / (values.length - 1);

    for (int i = 0; i < values.length; i++) {
      final x = i * stepX;
      final normalizedValue = range > 0 ? (values[i] - minValue) / range : 0.5;
      final y = size.height - (normalizedValue * size.height * 0.8) - (size.height * 0.1);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      // Draw points
      canvas.drawCircle(Offset(x, y), 3, pointPaint);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PieChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double total;

  PieChartPainter({
    required this.values,
    required this.colors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width < size.height ? size.width : size.height) / 2 - 10;
    
    double startAngle = -90 * (3.14159 / 180); // Start from top

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * 3.14159;
      final paint = Paint()
        ..color = colors.isNotEmpty ? colors[i % colors.length] : Colors.blue
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}