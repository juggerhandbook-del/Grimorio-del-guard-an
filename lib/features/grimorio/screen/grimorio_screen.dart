import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task_model.dart';
import '../../../logic/game_provider.dart';
import '../../../logic/task_provider.dart';
import '../widgets/quest_card.dart';
import 'add_mission_screen.dart';
import '../../projects/screen/projects_screen.dart';
import '../../pomodoro/screen/pomodoro_screen.dart'; // Importa la pantalla de Pomodoro

class GrimorioScreen extends StatefulWidget {
  const GrimorioScreen({super.key});

  @override
  State<GrimorioScreen> createState() => _GrimorioScreenState();
}

class _GrimorioScreenState extends State<GrimorioScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  void _completeTask(TaskModel task) {
    final gameProvider = context.read<GameProvider>();
    context.read<TaskProvider>().completeTask(task.id, _selectedDay).then((success) {
      if (success && mounted) {
        double xpGained = 0;
        switch (task.difficulty) {
          case TaskDifficulty.easy: xpGained = 10; break;
          case TaskDifficulty.medium: xpGained = 20; break;
          case TaskDifficulty.hard: xpGained = 35; break;
        }
        if (task.type == TaskType.habit) xpGained /= 2;

        gameProvider.gainXp(xpGained);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("¡Progreso! +${xpGained.toInt()} XP"), duration: const Duration(seconds: 1)),
        );
      }
    });
  }

  Future<void> _deleteTask(TaskModel task) async {
    ActionScope scope = ActionScope.single;

    if (task.type == TaskType.recurring) {
      final selectedScope = await showDialog<ActionScope>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Borrar Misión Recurrente"),
          content: const Text("¿Qué quieres borrar?"),
          actions: [
            TextButton(child: const Text("Solo esta"), onPressed: () => Navigator.of(ctx).pop(ActionScope.single)),
            TextButton(child: const Text("Esta y futuras"), onPressed: () => Navigator.of(ctx).pop(ActionScope.allFuture)),
          ],
        ),
      );
      if (selectedScope == null) return;
      scope = selectedScope;
    } else {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Confirmar Borrado"),
          content: const Text("¿Estás seguro de que quieres borrar esta misión?"),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Sí")),
          ],
        )
      );
      if (confirm != true) return;
    }

    if (mounted) {
      context.read<TaskProvider>().deleteTask(task, scope);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasksForDay = taskProvider.getTasksByDate(_selectedDay);

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.book),
            label: 'Gestas',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectsScreen())),
          ),
          SpeedDialChild(
            child: const Icon(Icons.add_task),
            label: 'Nueva Misión',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMissionScreen())),
          ),
          // Añadimos el botón para Pomodoro
          SpeedDialChild(
            child: const Icon(Icons.timer),
            label: 'Pomodoro',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PomodoroScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            locale: 'es_ES',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: true,
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.goldAccent.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.brownLeather,
                shape: BoxShape.circle,
              ),
            ),
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() => _calendarFormat = format);
              }
            },
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
          ),
          const Divider(height: 1, color: AppColors.brownLeather),
          Expanded(
            child: tasksForDay.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: tasksForDay.length,
                    itemBuilder: (context, index) {
                      final task = tasksForDay[index];
                      return QuestCard(
                        task: task,
                        onComplete: () => _completeTask(task),
                        onDelete: () => _deleteTask(task),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_moon_outlined, size: 60, color: AppColors.brownLeather.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            "No hay gestas para este día.",
            style: TextStyle(color: AppColors.brownLeather.withOpacity(0.5), fontSize: 16),
          ),
          const Text(
            "Pulsa '+' para añadir una nueva misión.",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}