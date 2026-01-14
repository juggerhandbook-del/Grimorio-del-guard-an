import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/game_provider.dart';
import 'constellation_screen.dart';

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
            icon: const Icon(Icons.hub_outlined),
            tooltip: 'Ver Constelación',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ConstellationScreen(projectId: projectId),
              ));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        tooltip: 'Añadir Capítulo',
        onPressed: () => _showAddItemDialog(context, projectId: projectId),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (project.description.isNotEmpty) ...[
                  Text(
                    project.description,
                    style: TextStyle(color: AppColors.brownLeather.withAlpha(200)),
                  ),
                  const SizedBox(height: 12),
                ],
                LinearProgressIndicator(
                  value: project.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.brownLeather.withAlpha(50),
                  color: AppColors.goldAccent,
                ),
                const SizedBox(height: 8),
                Text(
                  "${(project.progress * 100).toStringAsFixed(0)}% Completado",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Manten pulsado un capítulo para editarlo.",
                  style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: project.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 64, color: AppColors.brownLeather.withAlpha(100)),
                        const SizedBox(height: 16),
                        Text(
                          'Esta Saga aún no tiene capítulos.',
                          style: TextStyle(color: AppColors.brownLeather.withAlpha(150)),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 80),
                    children: project.items.map((item) => _buildTaskTile(context, item)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(BuildContext context, ProjectItem item) {
    final provider = context.read<ProjectProvider>();
    final bool isParent = item.subtasks.isNotEmpty;

    // Envolvemos el ExpansionTile en un GestureDetector para detectar el pulsado largo
    return GestureDetector(
      onLongPress: () {
        _showEditItemDialog(context, item);
      },
      child: ExpansionTile(
        key: ValueKey(item.id),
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
                onChanged: (value) => _toggleCompletion(context, item),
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
              onPressed: () => _confirmDelete(context, provider, item.id),
            ),
          ],
        ),
        children: item.subtasks.map((subtask) => Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: _buildTaskTile(context, subtask),
        )).toList(),
      ),
    );
  }

  void _toggleCompletion(BuildContext context, ProjectItem item) {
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
    context.read<ProjectProvider>().toggleItemCompletion(item.id);
  }

  void _confirmDelete(BuildContext context, ProjectProvider provider, String itemId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("¿Borrar capítulo?"),
        content: const Text("Esta acción eliminará también todas sus subtareas."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          TextButton(
            onPressed: () {
              provider.deleteProjectItem(itemId);
              Navigator.pop(ctx);
            },
            child: const Text("Borrar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- DIÁLOGO PARA AÑADIR (NUEVO ITEM) ---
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
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Título"),
              autofocus: true,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Descripción (Opcional)"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brownLeather,
              foregroundColor: AppColors.goldAccent,
            ),
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                final provider = context.read<ProjectProvider>();
                if (parentItemId != null) {
                  provider.addSubtask(
                    parentItemId: parentItemId,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                  );
                } else if (projectId != null) {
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

  // --- DIÁLOGO PARA EDITAR (EXISTENTE) ---
  void _showEditItemDialog(BuildContext context, ProjectItem item) {
    final titleCtrl = TextEditingController(text: item.title);
    final descCtrl = TextEditingController(text: item.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: const Text("Editar Capítulo"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Título"),
              autofocus: true,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Descripción (Opcional)"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brownLeather,
              foregroundColor: AppColors.goldAccent,
            ),
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                context.read<ProjectProvider>().updateProjectItem(
                  item.id,
                  newTitle: titleCtrl.text,
                  newDescription: descCtrl.text,
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text("GUARDAR"),
          ),
        ],
      ),
    );
  }
}