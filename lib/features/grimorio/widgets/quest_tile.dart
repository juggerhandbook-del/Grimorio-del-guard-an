import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task_model.dart';
import '../../../logic/task_provider.dart';
import '../screen/add_mission_screen.dart';

class QuestTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onComplete;

  // CORRECCIÓN: 'onDelete' ya no es necesario, el tile se autogestiona
  const QuestTile({
    super.key,
    required this.task,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.read<TaskProvider>();

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.bloodRed,
        child: const Icon(Icons.delete, color: AppColors.creamParchment),
      ),
      // --- CORRECCIÓN CLAVE: LÓGICA DE BORRADO AQUÍ ---
      confirmDismiss: (_) async {
        ActionScope scope = ActionScope.single; // Por defecto
        
        if (task.type == TaskType.recurring) {
          // Si es recurrente, preguntamos el alcance
          final selectedScope = await _showDeleteScopeDialog(context);
          if (selectedScope == null) return false; // Si cancela, no borra
          scope = selectedScope;
        } else {
          // Si no es recurrente, solo confirmamos
          final confirm = await _showDeleteConfirmation(context);
          if (!confirm) return false;
        }
        
        // Ejecutamos el borrado y permitimos el dismiss
        await taskProvider.deleteTask(task, scope);
        return true;
      },
      child: Container(
        // ... (el resto del Container y su contenido no cambia)
      ),
    );
  }

  // DIÁLOGO PARA TAREAS RECURRENTES
  Future<ActionScope?> _showDeleteScopeDialog(BuildContext context) {
    return showDialog<ActionScope>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Borrar Misión Recurrente"),
        content: const Text("¿Qué quieres borrar?"),
        actions: [
          TextButton(
            child: const Text("Solo esta"),
            onPressed: () => Navigator.of(ctx).pop(ActionScope.single),
          ),
          TextButton(
            child: const Text("Esta y futuras"),
            onPressed: () => Navigator.of(ctx).pop(ActionScope.allFuture),
          ),
        ],
      ),
    );
  }

  // DIÁLOGO PARA TAREAS NORMALES
  Future<bool> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar Borrado"),
        content: const Text("¿Estás seguro de que quieres borrar esta misión?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Sí")),
        ],
      ),
    ).then((value) => value ?? false);
  }

  // El resto de los métodos (_buildStandardTile, _buildHabitTile, etc.) no necesitan cambios
}