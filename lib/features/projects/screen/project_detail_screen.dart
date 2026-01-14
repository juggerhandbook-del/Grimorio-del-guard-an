import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/game_provider.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();
    
    ProjectModel project;
    try {
      project = projectProvider.projects.firstWhere((p) => p.id == projectId);
    } catch (e) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Error: Saga no encontrada.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'Añadir Capítulo',
            onPressed: () => _showAddItemDialog(context, projectId: projectId),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (project.description.isNotEmpty) ...[
                  Text(project.description, style: TextStyle(color: AppColors.brownLeather.withAlpha(200))),
                  const SizedBox(height: 12),
                ],
                LinearProgressIndicator(
                  value: project.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.brownLeather.withAlpha(50),
                  color: AppColors.goldAccent,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: project.items.isEmpty
                ? const Center(child: Text('Esta Saga aún no tiene capítulos.'))
                : ListView(
                    children: project.items.map((item) => _buildTaskTile(context, item)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET RECURSIVO PARA MOSTRAR TAREAS Y SUBTAREAS ---
  Widget _buildTaskTile(BuildContext context, ProjectItem item) {
    final provider = context.read<ProjectProvider>();
    final bool isParent = item.subtasks.isNotEmpty;

    return ExpansionTile(
      key: ValueKey(item.id), // Ayuda a Flutter a identificar los widgets
      initiallyExpanded: true,
      leading: isParent
          ? Icon(
              item.isCompleted ? Icons.check_circle : Icons.api,
              color: item.isCompleted ? AppColors.forestGreen : AppColors.brownLeather,
            )
          : Checkbox(
              value: item.isCompleted,
              activeColor: AppColors.goldAccent,
              checkColor: AppColors.brownLeather,
              onChanged: (value) {
                _toggleCompletion(context, item);
              },
            ),
      title: Text(
        item.title,
        style: TextStyle(
          decoration: !isParent && item.isCompleted ? TextDecoration.lineThrough : null,
          color: item.isCompleted ? Colors.grey[600] : AppColors.brownLeather,
        ),
      ),
      subtitle: item.description.isNotEmpty ? Text(item.description) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.add_task, size: 20),
            tooltip: 'Añadir Subtarea',
            onPressed: () => _showAddItemDialog(context, parentItemId: item.id),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
            tooltip: 'Borrar Tarea',
            onPressed: () => provider.deleteProjectItem(item.id),
          ),
        ],
      ),
      children: item.subtasks.map((subtask) => Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: _buildTaskTile(context, subtask),
      )).toList(),
    );
  }

  // --- LÓGICA DE ACCIONES ---

  void _toggleCompletion(BuildContext context, ProjectItem item) {
    // Otorgamos la recompensa SOLO si la tarea no estaba completada
    if (!item.isCompleted) {
      context.read<GameProvider>().gainXp(5.0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Paso completado! +5 XP"),
          duration: Duration(milliseconds: 800),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    }
    // ¡LLAMADA CORRECTA AL MÉTODO DEL PROVIDER!
    context.read<ProjectProvider>().toggleItemCompletion(item.id);
  }

  void _showAddItemDialog(BuildContext context, {String? projectId, String? parentItemId}) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: Text(parentItemId == null ? "Nuevo Capítulo" : "Nueva Subtarea"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Título")),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Descripción (Opcional)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                final provider = context.read<ProjectProvider>();
                if (parentItemId != null) {
                  // ¡LLAMADA CORRECTA A addSubtask!
                  provider.addSubtask(
                    parentItemId: parentItemId,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                  );
                } else if (projectId != null) {
                  // ¡LLAMADA CORRECTA A addProjectItem!
                  provider.addProjectItem(
                    projectId,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                  );
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text("AÑADIR"),
          ),
        ],
      ),
    );
  }
}