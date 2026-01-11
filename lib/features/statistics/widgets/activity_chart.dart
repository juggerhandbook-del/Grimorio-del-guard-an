import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ActivityChart extends StatelessWidget {
  final List<int> weeklyData; // Ejemplo: [2, 5, 3, 8, 4, 6, 9] (Tareas por día)

  const ActivityChart({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.creamParchment,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brownLeather),
      ),
      child: Column(
        children: [
          const Text(
            "Actividad de los Últimos 7 Días",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.brownLeather,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: _bottomTitles,
                      interval: 1,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                lineBarsData: [
                  LineChartBarData(
                    spots: _generateSpots(),
                    isCurved: true,
                    color: AppColors.forestGreen,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.forestGreen.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _generateSpots() {
    // Convierte la lista de enteros en puntos para el gráfico
    return List.generate(weeklyData.length, (index) {
      return FlSpot(index.toDouble(), weeklyData[index].toDouble());
    });
  }

  Widget _bottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(
      color: AppColors.stoneGrey,
      fontWeight: FontWeight.bold,
      fontSize: 10,
    );
    
    // Etiquetas simples para los días (D-6 hasta Hoy)
    String text;
    switch (value.toInt()) {
      case 0: text = 'D-6'; break;
      case 3: text = 'D-3'; break;
      case 6: text = 'Hoy'; break;
      default: text = '';
    }

    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(text, style: style),
    );
  }
}