import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ActivityChart extends StatelessWidget {
  final List<int> weeklyData;

  const ActivityChart({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    // Encontrar el día con más tareas para calcular la altura relativa
    int maxTasks = weeklyData.reduce((curr, next) => curr > next ? curr : next);
    if (maxTasks == 0) maxTasks = 1; // Evitar división por cero

    const days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.creamParchment,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brownLeather.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Rendimiento Semanal",
                style: TextStyle(
                  color: AppColors.brownLeather,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cinzel',
                ),
              ),
              Icon(Icons.bar_chart, color: AppColors.brownLeather.withOpacity(0.5)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final count = weeklyData[index];
              final heightFactor = count / maxTasks;
              final isToday = DateTime.now().weekday == (index + 1);

              return Column(
                children: [
                  // **MEJORA: Contador numérico de tareas**
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: count > 0 ? AppColors.brownLeather : Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // La Barra
                  Tooltip(
                    message: '$count gestas',
                    child: Container(
                      width: 12,
                      height: 80 * heightFactor + 4, // Altura mínima de 4
                      decoration: BoxDecoration(
                        color: isToday ? AppColors.goldAccent : AppColors.brownLeather,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // La Etiqueta del Día
                  Text(
                    days[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      color: isToday ? AppColors.brownLeather : Colors.grey,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}