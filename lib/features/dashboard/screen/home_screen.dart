// lib/features/dashboard/screen/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task_model.dart'; 
import '../../../logic/project_provider.dart';
import '../../../logic/task_provider.dart';
import '../../../logic/game_provider.dart';
import '../widgets/daily_focus_card.dart';
import '../widgets/past_tasks_dialog.dart';
import '../widgets/habit_streak_section.dart'; // 🔥 Importamos el nuevo widget
import '../../statistics/widgets/activity_chart.dart';
import '../../statistics/widgets/grimorio_heat_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasCheckedOverdue = false;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    if (taskProvider.tasks.isNotEmpty && !_hasCheckedOverdue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkOverdueTasks(taskProvider);
      });
    }

    final dailyStats = taskProvider.getHeatMapData();
    final projectStats = projectProvider.getProjectHeatMapData();
    final Map<DateTime, int> unifiedStats = Map.from(dailyStats);
    projectStats.forEach((date, count) {
      unifiedStats[date] = (unifiedStats[date] ?? 0) + count;
    });

    final focusTask = taskProvider.dailyFocusTask;
    
    // 🔥 Filtramos los hábitos para pasárselos al nuevo Widget
    final habitsList = taskProvider.tasks.where((t) => t.type == TaskType.habit).toList();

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

          // 🔥 LLAMAMOS AL NUEVO WIDGET AQUÍ
          HabitStreakSection(habits: habitsList),

          _buildSectionTitle('CRÓNICA SEMANAL'),
          const SizedBox(height: 12),
          ActivityChart(weeklyData: taskProvider.getWeeklyStats()),
          const SizedBox(height: 24),

          _buildSectionTitle('CONSTANCIA DEL MES'),
          const SizedBox(height: 12),
          GrimorioHeatMap(data: unifiedStats),
        ],
      ),
    );
  }

  Future<void> _checkOverdueTasks(TaskProvider taskProvider) async {
    if (_hasCheckedOverdue || !mounted) return;
    _hasCheckedOverdue = true;

    final gameProvider = context.read<GameProvider>();
    final now = DateTime.now();
    final todayNormalized = DateTime(now.year, now.month, now.day);

    List<TaskModel> overdueTasks = taskProvider.tasks.where((task) {
      if (task.isCompleted) return false;
      if (task.type == TaskType.habit) return false;
      
      final taskDateNormalized = DateTime(task.date.year, task.date.month, task.date.day);
      return taskDateNormalized.isBefore(todayNormalized);
    }).toList();
    
    final yesterday = todayNormalized.subtract(const Duration(days: 1));
    List<TaskModel> overdueHabits = taskProvider.tasks.where((task) {
        if (task.type != TaskType.habit) return false;
        
        final lastDateNormalized = DateTime(task.date.year, task.date.month, task.date.day);
        return lastDateNormalized.isAtSameMomentAs(yesterday) && !task.isCompleted;
    }).toList();

    overdueTasks.addAll(overdueHabits);

    if (overdueTasks.isNotEmpty && mounted) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PastTasksDialog(
          pendingTasks: overdueTasks,
          
          onCompletedInPast: (task) {
            TaskModel updatedTask;
            
            if (task.type == TaskType.habit) {
              updatedTask = task.copyWith(
                isCompleted: true,
                habitCurrentCount: task.habitTargetCount,
                completedAt: task.date,
                streak: task.streak + 1, // 🔥 Aumenta la Racha porque lo hizo ayer
              );
              _showSnack("Hábito de ayer recuperado.");
            } else {
              updatedTask = task.copyWith(
                isCompleted: true,
                completedAt: task.date,
              );
              _showSnack("Honor restaurado (+5 XP)");
            }

            taskProvider.updateTask(updatedTask, ActionScope.single);
            gameProvider.gainXp(5);
          },
          
          onReschedule: (task) {
            // 🔥 Si reprograma un hábito, la racha se rompe (cae a 0)
            final updatedTask = task.copyWith(
              date: DateTime.now(), 
              isCompleted: false, 
              habitCurrentCount: 0,
              streak: task.type == TaskType.habit ? 0 : task.streak, 
            );
            taskProvider.updateTask(updatedTask, ActionScope.single);
            _showSnack("Tarea reprogramada para hoy.");
          },
          
          onFail: (task) {
            if (task.type == TaskType.habit) {
              // 🔥 Si falla el hábito, la racha de días se pierde (cae a 0)
              final updatedTask = task.copyWith(
                date: DateTime.now(), 
                isCompleted: false, 
                habitCurrentCount: 0,
                streak: 0, 
              );
              taskProvider.updateTask(updatedTask, ActionScope.single);
            } else {
              taskProvider.deleteTask(task, ActionScope.single);
            }
            gameProvider.takeDamage(5);
            _showSnack("El destino cobra su precio (-5 HP)", isError: true);
          },
        ),
      );
      
      if (mounted) setState(() {});
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red[800] : AppColors.forestGreen,
      duration: const Duration(milliseconds: 1200),
    ));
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