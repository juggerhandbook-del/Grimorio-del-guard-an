import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/task_provider.dart'; // Aquí está definido ActionScope
import '../../../data/models/task_model.dart'; 
import '../../../core/utils/date_helpers.dart';
import '../widgets/daily_focus_card.dart';
import '../widgets/past_tasks_dialog.dart';
import '../../statistics/widgets/activity_chart.dart';
import '../../statistics/widgets/grimorio_heat_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  @override
  void initState() {
    super.initState();
    // Ejecutamos la revisión tras el primer renderizado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOverdueTasks();
    });
  }

  void _checkOverdueTasks() async {
    final taskProvider = context.read<TaskProvider>();
    final now = DateTime.now();
    final todayNormalized = DateTime(now.year, now.month, now.day);

    // Filtramos las tareas vencidas
    List<TaskModel> overdueTasks = taskProvider.tasks.where((task) {
      if (task.isCompleted) return false;

      final taskDateNormalized = DateTime(task.date.year, task.date.month, task.date.day);
      
      // Es vencida si la fecha es ANTES de hoy y NO es hoy
      bool isPast = taskDateNormalized.isBefore(todayNormalized);
      bool isToday = DateHelpers.isSameDay(task.date, now);

      return isPast && !isToday; 
    }).toList();

    if (overdueTasks.isNotEmpty && mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PastTasksDialog(
          pendingTasks: overdueTasks,
          onCompletedInPast: (task) {
            // Caso 1: La completaste en su día.
            // ActionScope.single = Solo afecta a esta tarea específica del pasado.
            final updatedTask = task.copyWith(
              isCompleted: true,
              completedAt: task.date, 
            );
            taskProvider.updateTask(updatedTask, ActionScope.single); 
          },
          onReschedule: (task) {
            // Caso 2: La mueves a hoy.
            // ActionScope.single = Movemos solo esta instancia.
            final updatedTask = task.copyWith(date: DateTime.now());
            taskProvider.updateTask(updatedTask, ActionScope.single);
          },
          onFail: (task) {
            // Caso 3: Eliminar/Fallar.
            // ActionScope.single = Borramos solo esta instancia.
            taskProvider.deleteTask(task, ActionScope.single);
            
            // Opcional: Daño al jugador
            // context.read<GameProvider>().takeDamage(10);
          },
        ),
      );
      // Refrescar UI al volver
      if (mounted) setState(() {});
    }
  }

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