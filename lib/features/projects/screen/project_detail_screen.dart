import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/game_provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final TextEditingController _itemController = TextEditingController();

  void _addItem() {
    if (_itemController.text.isNotEmpty) {
      context.read<ProjectProvider>().addProjectItem(widget.projectId, _itemController.text);
      _itemController.clear();
    }
  }

  void _toggleItem(String itemId, bool currentStatus) {
    context.read<ProjectProvider>().toggleItem(widget.projectId, itemId);
    
    // Recompensa pequeña por cada paso
    if (!currentStatus) { // Si estaba false y pasa a true
      context.read<GameProvider>().gainXp(5.0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Paso completado! +5 XP"), 
          duration: Duration(milliseconds: 800),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Buscamos el proyecto actualizado en el provider
    final project = context.watch<ProjectProvider>().projects.firstWhere(
      (p) => p.id == widget.projectId,
      orElse: () => ProjectModel(id: '', title: 'Error', items: [], createdAt: DateTime.now()),
    );

    if (project.id.isEmpty) return const Scaffold(body: Center(child: Text("Gesta no encontrada")));

    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: Column(
        children: [
          // Input para añadir pasos
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.brownLeather.withOpacity(0.1),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: const InputDecoration(
                      hintText: "Añadir nuevo paso...",
                      fillColor: AppColors.creamParchment,
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add_circle, size: 40, color: AppColors.brownLeather),
                )
              ],
            ),
          ),
          
          // Lista de pasos
          Expanded(
            child: ListView.builder(
              itemCount: project.items.length,
              itemBuilder: (ctx, index) {
                final item = project.items[index];
                return ListTile(
                  leading: Checkbox(
                    value: item.isCompleted,
                    activeColor: AppColors.goldAccent,
                    checkColor: AppColors.brownLeather,
                    onChanged: (_) => _toggleItem(item.id, item.isCompleted),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                      color: item.isCompleted ? Colors.grey : AppColors.brownLeather,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}