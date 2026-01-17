import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/task_provider.dart';
import '../widgets/daily_focus_card.dart';
import '../../statistics/widgets/activity_chart.dart';
import '../../statistics/widgets/grimorio_heat_map.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final focusTask = taskProvider.dailyFocusTask;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('FOCO DIARIO'),
          const SizedBox(height: 12),
          if (focusTask != null)
            DailyFocusCard(
              title: focusTask.title,
              subtitle: taskProvider.getCategoryById(focusTask.categoryId).name,
              icon: Icons.star_border_purple500_outlined,
            )
          else
            // **MEJORA: 'const' añadido para optimizar.**
            const DailyFocusCard(
              title: "¡Todo listo por hoy!",
              subtitle: "Buen trabajo, guardián.",
              icon: Icons.check_circle_outline,
            ),
          const SizedBox(height: 24),

          _buildSectionTitle('CRÓNICA SEMANAL'),
          const SizedBox(height: 12),
          ActivityChart(weeklyData: taskProvider.getWeeklyStats()),
          const SizedBox(height: 24),

          _buildSectionTitle('CONSTANCIA DEL MES'),
          const SizedBox(height: 12),
          GrimorioHeatMap(data: taskProvider.getHeatMapData()),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    // **MEJORA: 'const' añadido para optimizar.**
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.stoneGrey,
          letterSpacing: 1.5,
          fontFamily: 'Cinzel',
        ),
      ),
    );
  }
}