import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task_model.dart';
import '../screen/add_mission_screen.dart';

class QuestCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const QuestCard({
    super.key,
    required this.task,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    bool isCompleted = task.type == TaskType.habit ? task.isCompleted : task.isCompleted;
    
    // Formateamos la hora: Ej. "14:30"
    final timeString = DateFormat('HH:mm').format(task.date);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      // Actualizado a withValues para evitar deprecación
      color: isCompleted ? AppColors.creamParchment.withValues(alpha: 0.6) : AppColors.creamParchment,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: _getDifficultyColor(), width: 2),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddMissionScreen(taskToEdit: task)),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Checkbox o Botón de Hábito
              if (task.type != TaskType.habit)
                Checkbox(
                  value: isCompleted,
                  onChanged: isCompleted ? null : (_) => onComplete(),
                  activeColor: AppColors.forestGreen,
                )
              else
                _buildHabitButton(),
              
              const SizedBox(width: 8),

              // Título, Hora y Descripción
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- CORRECCIÓN AQUÍ ---
                    // Solo mostramos la hora si NO es hábito Y si tiene hora específica activada
                    if (task.type != TaskType.habit && task.hasSpecificTime)
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: AppColors.brownLeather.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Text(
                            timeString,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brownLeather.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    
                    // Título
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        color: isCompleted ? AppColors.stoneGrey : AppColors.brownLeather,
                      ),
                    ),
                    
                    // Descripción
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: isCompleted ? AppColors.stoneGrey.withValues(alpha: 0.8) : AppColors.brownLeather.withValues(alpha: 0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Botón de Borrar
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.bloodRed, size: 24),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHabitButton() {
    return InkWell(
      onTap: task.isCompleted ? null : onComplete,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!task.isCompleted)
              const Icon(Icons.add, color: AppColors.forestGreen),
            Text(
              "${task.habitCurrentCount}/${task.habitTargetCount}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: task.isCompleted ? AppColors.forestGreen : AppColors.brownLeather,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor() {
    switch (task.difficulty) {
      case TaskDifficulty.easy: return Colors.green.shade700;
      case TaskDifficulty.medium: return Colors.orange.shade800;
      case TaskDifficulty.hard: return Colors.red.shade800;
    }
  }
}