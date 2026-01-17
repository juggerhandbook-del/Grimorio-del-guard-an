import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

// NOTA TÉCNICA: Este widget está diseñado para RENDERIZAR datos.
// Ahora espera que el `Map data` que se le proporciona contenga
// únicamente las entradas correspondientes al mes actual.
// El filtrado de datos debe realizarse en la capa de lógica (Provider).

class GrimorioHeatMap extends StatelessWidget {
  final Map<DateTime, int> data;

  const GrimorioHeatMap({super.key, required this.data});

  // Helper para obtener el nombre del mes en español
  String _getSpanishMonthName(int month) {
    const monthNames = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return monthNames[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    // Ordenamos las fechas para una visualización cronológica
    final sortedKeys = data.keys.toList()..sort();
    final currentMonthName = _getSpanishMonthName(DateTime.now().month);
    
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
          // **MEJORA: Título dinámico para el mes actual**
          Text(
            "Consistencia de $currentMonthName",
            style: const TextStyle(
              color: AppColors.goldAccent,
              fontFamily: 'Cinzel',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          // Si no hay datos, mostrar un mensaje
          if (sortedKeys.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  "Aún no hay gestas registradas este mes.",
                  style: TextStyle(color: AppColors.creamParchment.withOpacity(0.7)),
                ),
              ),
            )
          else
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: sortedKeys.map((date) {
                final count = data[date] ?? 0;
                final today = DateTime.now();
                final isToday = today.day == date.day && today.month == date.month && today.year == date.year;

                return Tooltip(
                  message: '${date.day}/${date.month}: $count completadas',
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _getColorForCount(count),
                      borderRadius: BorderRadius.circular(2),
                      border: isToday
                          ? Border.all(color: Colors.white, width: 1.5)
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