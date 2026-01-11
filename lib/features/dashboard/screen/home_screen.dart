import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/task_provider.dart';
import '../widgets/daily_focus_card.dart';
// CORRECCIÓN: Usamos la ruta de paquete absoluta para no fallar
import 'package:guardian_del_grimorio_digital/features/statistics/widgets/activity_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasksForToday = taskProvider.getTasksByDate(DateTime.now());
    final pendingTasksCount = tasksForToday.where((t) => !t.isCompleted).length;

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              "OBJETIVO DE HOY",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.stoneGrey,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            DailyFocusCard(
              title: pendingTasksCount > 0
                  ? "$pendingTasksCount Gestas Pendientes"
                  : "¡Día Conquistado!",
              subtitle: pendingTasksCount > 0
                  ? "Concéntrate y avanza hacia tu leyenda."
                  : "Has completado todas tus gestas de hoy. ¡Buen trabajo!",
              icon: pendingTasksCount > 0 ? Icons.checklist_rtl : Icons.workspace_premium,
            ),
            const SizedBox(height: 40),
            const Text(
              "CRÓNICA SEMANAL",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.stoneGrey,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            ActivityChart(
              weeklyData: const [3, 5, 2, 8, 4, 7, 5],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}