import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class GrimorioHeatMap extends StatelessWidget {
  final Map<DateTime, int> data;

  const GrimorioHeatMap({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Ordenamos las fechas
    final sortedKeys = data.keys.toList()..sort();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brownLeather,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.goldAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Consistencia Arcana (Últimos 30 días)",
            style: TextStyle(
              color: AppColors.goldAccent,
              fontFamily: 'Cinzel',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: sortedKeys.map((date) {
              final count = data[date] ?? 0;
              return Tooltip(
                message: '${date.day}/${date.month}: $count completadas',
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: _getColorForCount(count),
                    borderRadius: BorderRadius.circular(2),
                    border: DateTime.now().day == date.day && DateTime.now().month == date.month
                        ? Border.all(color: Colors.white, width: 1)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getColorForCount(int count) {
    if (count == 0) return AppColors.creamParchment.withOpacity(0.2);
    if (count == 1) return const Color(0xFF81C784); // Verde muy suave
    if (count <= 3) return const Color(0xFF4CAF50); // Verde normal
    if (count <= 5) return const Color(0xFF2E7D32); // Verde bosque
    return const Color(0xFF1B5E20); // Verde oscuro intenso (Alta productividad)
  }
}