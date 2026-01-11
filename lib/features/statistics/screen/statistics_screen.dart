import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../../../logic/task_provider.dart';
import '../../../logic/project_provider.dart';
import '../widgets/stat_summary_card.dart';
import '../widgets/activity_chart.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Obtener datos de todos los providers
    final gameProvider = context.watch<GameProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>(); // Asegúrate de haberlo añadido al main si lo usas

    final character = gameProvider.character;
    final tasks = taskProvider.tasks;
    final projects = projectProvider.projects;

    // 2. Cálculos Estadísticos
    final int totalTasks = tasks.length;
    final int completedTasks = tasks.where((t) => t.isCompleted).length;
    final int totalProjects = projects.length;
    
    // Cálculo de porcentaje de éxito
    double completionRate = 0;
    if (totalTasks > 0) {
      completionRate = (completedTasks / totalTasks) * 100;
    }

    // Generar datos dummy para el gráfico (En una app real, agruparías tasks por fecha)
    // Aquí simulamos que has hecho algunas tareas
    final List<int> chartData = [2, 4, 1, 5, 2, 6, completedTasks > 10 ? 8 : completedTasks];

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        title: const Text("Crónicas del Guardián"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- ENCABEZADO ---
            Text(
              "Registro de Hazañas",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.brownLeather.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 16),

            // --- GRID DE RESUMEN ---
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                StatSummaryCard(
                  label: "Nivel Actual",
                  value: "${character?.level ?? 1}",
                  icon: Icons.auto_awesome,
                  accentColor: AppColors.goldAccent,
                ),
                StatSummaryCard(
                  label: "Misiones Completadas",
                  value: "$completedTasks",
                  icon: Icons.check_circle_outline,
                  accentColor: AppColors.forestGreen,
                ),
                StatSummaryCard(
                  label: "Tasa de Éxito",
                  value: "${completionRate.toStringAsFixed(1)}%",
                  icon: Icons.pie_chart,
                  accentColor: Colors.blueAccent,
                ),
                StatSummaryCard(
                  label: "Gestas Activas",
                  value: "$totalProjects",
                  icon: Icons.book,
                  accentColor: Colors.orangeAccent,
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --- GRÁFICO ---
            const ActivityChart(weeklyData: [3, 5, 2, 8, 4, 7, 5]), // Datos de ejemplo
            
            const SizedBox(height: 20),
            
            // --- DETALLES EXTRA ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brownLeather.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.brownLeather),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Tu mayor racha de productividad fue hace 3 días. ¡Sigue así, Guardián!",
                      style: TextStyle(color: AppColors.brownLeather.withOpacity(0.8)),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}