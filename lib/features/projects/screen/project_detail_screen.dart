import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/game_provider.dart';
import 'constellation_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  bool _hideCompleted = false;

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();
    
    ProjectModel project;
    try {
      project = projectProvider.projects.firstWhere((p) => p.id == widget.projectId);
    } catch (e) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Error: Saga no encontrada.')),
      );
    }

    final visibleItems = project.items.where((item) {
      return _hideCompleted ? !item.isCompleted : true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          IconButton(
            icon: Icon(
              _hideCompleted ? Icons.visibility_off : Icons.visibility,
              color: AppColors.goldAccent,
            ),
            tooltip: _hideCompleted ? 'Mostrar todo' : 'Ocultar completadas',
            onPressed: () {
              setState(() {
                _hideCompleted = !_hideCompleted;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.hub_outlined),
            tooltip: 'Ver Constelación',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ConstellationScreen(projectId: widget.projectId),
              ));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        tooltip: 'Añadir Capítulo',
        onPressed: () => _showAddItemDialog(context, projectId: widget.projectId),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${(project.progress * 100).toStringAsFixed(0)}% Completado",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Text(
                      "Mantén pulsado para editar",
                      style: TextStyle(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.brownLeather),
          Expanded(
            child: visibleItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 64, color: AppColors.brownLeather.withAlpha(100)),
                        const SizedBox(height: 16),
                        Text(
                          project.items.isEmpty 
                              ? 'Esta Saga aún no tiene capítulos.' 
                              : 'Todas las tareas están completas.',
                          style: TextStyle(color: AppColors.brownLeather.withAlpha(150)),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
                    children: visibleItems.map((item) => _buildTaskTile(context, item)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(BuildContext context, ProjectItem item) {
    final provider = context.read<ProjectProvider>();
    final bool isParent = item.subtasks.isNotEmpty;

    final visibleSubtasks = item.subtasks.where((sub) {
      return _hideCompleted ? !sub.isCompleted : true;
    }).toList();

    // Formato de fecha
    String? dateString;
    if (item.deadline != null) {
      dateString = "${item.deadline!.day}/${item.deadline!.month}";
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.creamParchment, 
        border: Border.all(color: AppColors.brownLeather.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          )
        ],
      ),
      child: GestureDetector(
        onLongPress: () {
          _showEditItemDialog(context, item);
        },
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            key: ValueKey(item.id),
            initiallyExpanded: visibleSubtasks.isNotEmpty && !item.isCompleted, 
            tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            childrenPadding: EdgeInsets.zero,
            leading: IconButton(
              icon: Icon(
                item.isCompleted ? Icons.check_circle : (isParent ? Icons.circle_outlined : Icons.check_box_outline_blank),
                color: item.isCompleted ? AppColors.forestGreen : AppColors.brownLeather,
              ),
              onPressed: () => _toggleCompletion(context, item),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                      color: item.isCompleted ? Colors.grey[600] : AppColors.brownLeather,
                      fontWeight: isParent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                // --- CHIP DE FECHA ---
                if (dateString != null && !item.isCompleted)
                   Padding(
                     padding: const EdgeInsets.only(left: 8.0),
                     child: Chip(
                       label: Text(dateString, style: const TextStyle(fontSize: 10, color: Colors.white)),
                       backgroundColor: AppColors.brownLeather.withOpacity(0.7),
                       padding: EdgeInsets.zero,
                       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                       visualDensity: VisualDensity.compact,
                     ),
                   )
              ],
            ),
            subtitle: item.description.isNotEmpty 
              ? Text(
                  item.description, 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColors.brownLeather.withOpacity(0.6)),
                ) 
              : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isParent) 
                   const Icon(Icons.keyboard_arrow_down, color: AppColors.goldAccent),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: AppColors.brownLeather),
                  onSelected: (value) {
                    if (value == 'add') _showAddItemDialog(context, parentItemId: item.id);
                    if (value == 'delete') _confirmDelete(context, provider, item.id);
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'add',
                      child: Row(children: [Icon(Icons.add_task, size: 18), SizedBox(width: 8), Text('Subtarea')]),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Borrar')]),
                    ),
                  ],
                ),
              ],
            ),
            children: visibleSubtasks.map((subtask) => Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
              child: _buildTaskTile(context, subtask),
            )).toList(),
          ),
        ),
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
        backgroundColor: AppColors.creamParchment,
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

  // --- DIÁLOGO PARA AÑADIR (CON FECHA) ---
  void _showAddItemDialog(BuildContext context, {String? projectId, String? parentItemId}) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? selectedDate; // Variable local para la fecha

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder( // Necesario para refrescar el diálogo al elegir fecha
        builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: AppColors.creamParchment,
            title: Text(parentItemId == null ? "Nuevo Capítulo" : "Nueva Subtarea", style: const TextStyle(color: AppColors.brownLeather)),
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
                const SizedBox(height: 20),
                // SELECTOR DE FECHA
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.calendar_today, color: selectedDate == null ? Colors.grey : AppColors.brownLeather),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: AppColors.brownLeather,
                                  onPrimary: AppColors.goldAccent,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setStateDialog(() {
                            selectedDate = picked;
                          });
                        }
                      },
                    ),
                    Text(
                      selectedDate == null 
                          ? "Sin fecha límite" 
                          : "Para el: ${selectedDate!.day}/${selectedDate!.month}",
                      style: TextStyle(
                        color: selectedDate == null ? Colors.grey : AppColors.brownLeather,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    if (selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                        onPressed: () => setStateDialog(() => selectedDate = null),
                      )
                  ],
                )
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
                        deadline: selectedDate, // Guardamos la fecha
                      );
                    } else if (projectId != null) {
                      provider.addProjectItem(
                        projectId,
                        title: titleCtrl.text,
                        description: descCtrl.text,
                        deadline: selectedDate, // Guardamos la fecha
                      );
                    }
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("AÑADIR"),
              ),
            ],
          );
        }
      ),
    );
  }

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