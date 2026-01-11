import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class StatBar extends StatelessWidget {
  final String label;
  final double current;
  final double max;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;

  const StatBar({
    super.key,
    required this.label,
    required this.current,
    required this.max,
    required this.color,
    this.backgroundColor = Colors.black26,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Calculamos el porcentaje (0.0 a 1.0)
    final double percentage = (current / max).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiqueta y Valores numéricos
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            ),
            Text(
              "${current.toInt()} / ${max.toInt()}",
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ],
        ),
        const SizedBox(height: 4),
        
        // La Barra Visual
        Container(
          height: 12,
          width: double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.brownLeather.withOpacity(0.3)),
          ),
          child: Stack(
            children: [
              // Barra de relleno
              FractionallySizedBox(
                widthFactor: percentage,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.6),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}