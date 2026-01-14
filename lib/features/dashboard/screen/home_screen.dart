import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/task_provider.dart';
import '../widgets/daily_focus_card.dart';
// Asegúrate de que estos imports apunten a donde moviste los archivos
import '../../statistics/widgets/activity_chart.dart';
import '../../statistics/widgets/grimorio_heat_map.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Obtenemos los datos en tiempo real
    final taskProvider = context.watch<TaskProvider>();
    // Ya no necesitamos el GameProvider aquí para las stats del tótem
    
    // Datos para el Objetivo de Hoy
    final tasksForToday = taskProvider.getTasksByDate(DateTime.now());
    final pendingTasksCount = tasksForToday.where((t) => !t.isCompleted).length;
    
    // Datos para las gráficas (Calculados en tiempo real)
    final weeklyStats = taskProvider.getWeeklyStats();
    final heatMapData = taskProvider.getHeatMapData();

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            
            // --- SECCIÓN 1: OBJETIVO DEL DÍA ---
            _buildSectionTitle("OBJETIVO DE HOY"),
            const SizedBox(height: 8),
            DailyFocusCard(
              title: pendingTasksCount > 0
                  ? "$pendingTasksCount Gestas Pendientes"
                  : "¡Día Conquistado!",
              subtitle: pendingTasksCount > 0
                  ? "Concéntrate y avanza hacia tu leyenda."
                  : "Has completado todas tus gestas de hoy. ¡Descansa, Guardián!",
              icon: pendingTasksCount > 0 ? Icons.checklist_rtl : Icons.workspace_premium,
            ),
            
            const SizedBox(height: 30),

            // --- SECCIÓN 2: CRÓNICA SEMANAL (Barras Reales) ---
            _buildSectionTitle("CRÓNICA SEMANAL"),
            const SizedBox(height: 8),
            ActivityChart(weeklyData: weeklyStats),
            
            const SizedBox(height: 30),

            // --- SECCIÓN 3: MAPA DE CALOR (Mes actual - 30 días) ---
            _buildSectionTitle("CONSTANCIA"),
            const SizedBox(height: 8),
            GrimorioHeatMap(data: heatMapData),
            
            const SizedBox(height: 40), // Espacio final
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppColors.stoneGrey,
        letterSpacing: 1.5,
        // fontFamily: 'Cinzel', // Descomenta si usas la fuente
      ),
    );
  }
}