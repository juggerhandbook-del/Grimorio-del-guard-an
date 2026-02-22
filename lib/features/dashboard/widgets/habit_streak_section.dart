// lib/features/dashboard/widgets/habit_streak_section.dart

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task_model.dart';

const Color _colorCuero = Color(0xFF5D4037);
const Color _colorPergamino = Color(0xFFFDF5E6);

class HabitStreakSection extends StatelessWidget {
  final List<TaskModel> habits;

  const HabitStreakSection({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('LLAMAS DE VOLUNTAD'),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: habits.length,
          itemBuilder: (context, index) {
            final habit = habits[index];
            final isDoneToday = habit.isCompleted;

            // 🔥 Calculamos cuánto tiempo lleva vivo este hábito
            final now = DateTime.now();
            final start = DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day);
            final today = DateTime(now.year, now.month, now.day);
            final daysSinceStart = today.difference(start).inDays;
            
            final String timeText = daysSinceStart == 0 
                ? "Senda forjada hoy" 
                : "Senda forjada hace $daysSinceStart días";

            return Container(
              margin: const EdgeInsets.only(bottom: 8.0),
              decoration: BoxDecoration(
                color: _colorPergamino,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDoneToday ? AppColors.goldAccent : _colorCuero.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                title: Text(
                  habit.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _colorCuero,
                    decoration: isDoneToday ? TextDecoration.lineThrough : null,
                  ),
                ),
                // 🔥 Subtítulo enriquecido con la fecha de inicio
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      isDoneToday 
                          ? const Text("Mantenido por hoy", style: TextStyle(color: AppColors.forestGreen, fontSize: 12, fontWeight: FontWeight.bold))
                          : const Text("Requiere tu atención", style: TextStyle(color: _colorCuero, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        timeText, 
                        style: TextStyle(color: _colorCuero.withOpacity(0.7), fontSize: 11, fontStyle: FontStyle.italic)
                      ),
                    ],
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: habit.streak > 0 ? _colorCuero : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.goldAccent, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: habit.streak > 0 ? AppColors.goldAccent : _colorPergamino,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${habit.streak}",
                        style: const TextStyle(
                          color: _colorPergamino,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          fontFamily: 'Cinzel',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
      ],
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