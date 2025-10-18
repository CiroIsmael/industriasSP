import 'package:flutter/material.dart';
import '../models/producto.dart';

class ProductoItem extends StatelessWidget {
  final Producto producto;
  final VoidCallback? onTap;
  final bool showStatus;

  const ProductoItem({
    super.key,
    required this.producto,
    this.onTap,
    this.showStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen del producto
              _buildProductImage(context),
              const SizedBox(width: 16),
              // Información del producto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (producto.descripcion.isNotEmpty)
                      Text(
                        producto.descripcion,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (showStatus) ...[
                      const SizedBox(height: 8),
                      _buildEstadoWidget(producto.estado),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          producto.imagen,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.inventory_2_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            );
          },
        ),
      ),
    );
  }

  Widget _buildEstadoWidget(String estado) {
    final (backgroundColor, textColor) = _getEstadoColors(estado);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        estado.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  (Color, Color) _getEstadoColors(String estado) {
    final lowerEstado = estado.toLowerCase();

    if (lowerEstado.contains('revisión') || lowerEstado.contains('producción')) {
      return (Colors.blue.shade100, Colors.blue.shade800);
    } else if (lowerEstado.contains('cumplimiento') || lowerEstado.contains('completado')) {
      return (Colors.green.shade100, Colors.green.shade800);
    } else if (lowerEstado.contains('pendiente') || lowerEstado.contains('espera')) {
      return (Colors.orange.shade100, Colors.orange.shade800);
    } else if (lowerEstado.contains('error') || lowerEstado.contains('problema')) {
      return (Colors.red.shade100, Colors.red.shade800);
    } else {
      return (Colors.grey.shade200, Colors.grey.shade800);
    }
  }
}