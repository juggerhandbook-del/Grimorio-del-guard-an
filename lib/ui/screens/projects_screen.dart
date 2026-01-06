import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// Imports de la nueva arquitectura
import '../../data/models/project_model.dart';
import '../../data/models/task_model.dart';
import '../../logic/task_provider.dart';
import '../../logic/game_provider.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  
  void _addProject() {
    TextEditingController titleCtrl = TextEditingController();
    TextEditingController descCtrl = TextEditingController();
    DateTime deadline = DateTime.now().add(const Duration(days: 7));

    showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                backgroundColor: const Color(0xFFFFF8E1),
                title: const Text("Nueva Gesta (Proyecto)"),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: "Título de la Gesta")),
                  TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: "Descripción")),
                  const SizedBox(height: 10),
                  ListTile(
                    title: Text("Fecha límite: ${DateFormat('dd/MM/yyyy').format(deadline)}"),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final d = await showDatePicker(
                          context: context,
                          initialDate: deadline,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030));
                      if (d != null) setDialogState(() => deadline = d);
                    },
                  )
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancelar")),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5D4037),
                        foregroundColor: Colors.white),
                    onPressed: () {
                      if (titleCtrl.text.isNotEmpty) {
                        final newProject = Project(
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            deadline: deadline,
                          );
                        context.read<TaskProvider>().addProject(newProject);
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text("Crear"),
                  )
                ],
              ),
            ));
  }

  void _openProjectDetails(Project project) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ProjectDetailScreen(project: project)));
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<TaskProvider>().projects;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      appBar: AppBar(
        title: const Text("Gestas Heroicas"),
        backgroundColor: const Color(0xFF5D4037),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        onPressed: _addProject,
        child: const Icon(Icons.add_business, color: Colors.white),
      ),
      body: projects.isEmpty
          ? const Center(
              child: Text(
                  "No hay Gestas activas.\n¡Comienza un nuevo proyecto!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.brown)))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                Project p = projects[index];
                double progress = p.progress;
                return Card(
                  color: const Color(0xFFFFF8E1),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _openProjectDetails(p),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  child: Text(p.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16))),
                              if (p.isCompleted)
                                const Icon(Icons.emoji_events,
                                    color: Colors.amber),
                            ],
                          ),
                          if (p.description.isNotEmpty)
                            Text(p.description,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[700]),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                              value: progress,
                              color: p.isCompleted
                                  ? Colors.amber
                                  : const Color(0xFF2E7D32),
                              backgroundColor: Colors.brown[100]),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("${(progress * 100).toInt()}% Completado",
                                  style: const TextStyle(fontSize: 10)),
                              Text(
                                  "Límite: ${DateFormat('dd/MM').format(p.deadline)}",
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red)),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({
    super.key,
    required this.project,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  
  void _editProject() {
    TextEditingController titleCtrl = TextEditingController(text: widget.project.title);
    TextEditingController descCtrl = TextEditingController(text: widget.project.description);
    DateTime tempDeadline = widget.project.deadline;

    showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
              builder: (context, setDialogState) => AlertDialog(
                backgroundColor: const Color(0xFFFFF8E1),
                title: const Text("Editar Gesta"),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                   TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Título")),
                   TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Descripción")),
                   ListTile(
                    title: Text("Fecha límite: ${DateFormat('dd/MM/yyyy').format(tempDeadline)}"),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final d = await showDatePicker(context: context, initialDate: tempDeadline, firstDate: DateTime.now(), lastDate: DateTime(2030));
                      if (d != null) setDialogState(() => tempDeadline = d);
                    },
                  )
                ]),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D4037), foregroundColor: Colors.white),
                    onPressed: () {
                      if (titleCtrl.text.isNotEmpty) {
                        setState(() {
                          widget.project.title = titleCtrl.text;
                          widget.project.description = descCtrl.text;
                          widget.project.deadline = tempDeadline;
                        });
                        context.read<TaskProvider>().updateProjectData();
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text("Guardar"),
                  )
                ],
              ),
            ));
  }

  void _confirmDelete() {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text("¿Abandonar Gesta?"),
              content: const Text("Si borras este proyecto, se perderán todas sus tareas y progreso."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                TextButton(
                    onPressed: () {
                      context.read<TaskProvider>().deleteProject(widget.project);
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    child: const Text("Borrar", style: TextStyle(color: Colors.red))),
              ],
            ));
  }

  // [MEJORA] Diálogo con soporte para Subtareas
  void _showTaskDialog({Task? taskToEdit}) {
    bool isEditing = taskToEdit != null;
    TextEditingController titleCtrl = TextEditingController(text: isEditing ? taskToEdit.title : "");
    TextEditingController noteCtrl = TextEditingController(text: isEditing ? taskToEdit.description : "");
    DateTime taskDeadline = isEditing && taskToEdit.deadline != null ? taskToEdit.deadline! : widget.project.deadline;
    TaskPriority selectedPriority = isEditing ? taskToEdit.priority : TaskPriority.medium;

    // Controladores para subtareas
    List<TextEditingController> subtaskCtrls = [];
    if (isEditing) {
      for (var sub in taskToEdit.subtasks) {
        subtaskCtrls.add(TextEditingController(text: sub.title));
      }
    }

    showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
                  backgroundColor: const Color(0xFFFFF8E1),
                  title: Text(isEditing ? "Editar Tarea" : "Nueva Tarea"),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                            controller: titleCtrl,
                            decoration: const InputDecoration(hintText: "Título (Ej: Investigar tema)")),
                        const SizedBox(height: 10),
                        TextField(
                          controller: noteCtrl,
                          decoration: const InputDecoration(hintText: "Nota explicativa (Opcional)"),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 10),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text("Para el: ${DateFormat('dd/MM').format(taskDeadline)}"),
                          trailing: const Icon(Icons.calendar_today, size: 20),
                          onTap: () async {
                            final d = await showDatePicker(
                                context: context,
                                initialDate: taskDeadline,
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2030));
                            if (d != null) setDialogState(() => taskDeadline = d);
                          },
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildPriorityBtn("Baja", TaskPriority.low, Colors.green, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                            _buildPriorityBtn("Media", TaskPriority.medium, Colors.orange, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                            _buildPriorityBtn("Alta", TaskPriority.high, Colors.red, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                          ],
                        ),
                        const Divider(),
                        // SECCIÓN DE SUBTAREAS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Pasos (Subtareas)", style: TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle, color: Colors.green),
                              onPressed: () {
                                setDialogState(() {
                                  subtaskCtrls.add(TextEditingController());
                                });
                              },
                            )
                          ],
                        ),
                        ...subtaskCtrls.asMap().entries.map((entry) => Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: entry.value,
                                decoration: InputDecoration(hintText: "Paso ${entry.key + 1}", isDense: true),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle, color: Colors.red, size: 16),
                              onPressed: () {
                                setDialogState(() {
                                  subtaskCtrls.removeAt(entry.key);
                                });
                              },
                            )
                          ],
                        )),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                    ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D4037), foregroundColor: Colors.white),
                        onPressed: () {
                          if (titleCtrl.text.isNotEmpty) {
                            // Procesar subtareas
                            List<Subtask> finalSubtasks = [];
                            for (var ctrl in subtaskCtrls) {
                              if (ctrl.text.isNotEmpty) {
                                finalSubtasks.add(Subtask(title: ctrl.text));
                              }
                            }

                            // Preservar estado de completado si editamos
                            if (isEditing && finalSubtasks.length == taskToEdit.subtasks.length) {
                               for (int i=0; i<finalSubtasks.length; i++) {
                                 finalSubtasks[i].isCompleted = taskToEdit.subtasks[i].isCompleted;
                               }
                            }

                            setState(() {
                              if (isEditing) {
                                taskToEdit.title = titleCtrl.text;
                                taskToEdit.description = noteCtrl.text;
                                taskToEdit.deadline = taskDeadline;
                                taskToEdit.priority = selectedPriority;
                                taskToEdit.subtasks = finalSubtasks;
                              } else {
                                widget.project.tasks.add(Task(
                                    title: titleCtrl.text,
                                    category: "Proyecto",
                                    deadline: taskDeadline,
                                    description: noteCtrl.text,
                                    priority: selectedPriority,
                                    subtasks: finalSubtasks
                                ));
                              }
                            });
                            
                            context.read<TaskProvider>().updateProjectData();
                            Navigator.pop(ctx);
                          }
                        },
                        child: Text(isEditing ? "Guardar" : "Añadir"))
                  ],
                )));
  }

  Widget _buildPriorityBtn(String label, TaskPriority p, Color color, TaskPriority current, Function(TaskPriority) onTap) {
    bool isSelected = p == current;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.3),
      labelStyle: TextStyle(color: isSelected ? color : Colors.grey),
      checkmarkColor: color,
      onSelected: (_) => onTap(p),
    );
  }

  void _toggleTask(Task t, bool? val) {
    setState(() {
      t.isCompleted = val ?? false;
      
      if (t.isCompleted) {
        context.read<GameProvider>().gainXp(15);
      } else {
        // Opcional: quitar XP
      }

      if (widget.project.progress >= 1.0 && !widget.project.isCompleted) {
        widget.project.isCompleted = true;
        context.read<GameProvider>().gainXp(200);
        context.read<GameProvider>().gainOrbs(20);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("¡GESTA COMPLETADA! +200 XP | +20 Orbes"),
          backgroundColor: Colors.amber,
          duration: Duration(seconds: 3),
        ));
      }
    });
    context.read<TaskProvider>().updateProjectData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      appBar: AppBar(
        title: Text(widget.project.title),
        backgroundColor: const Color(0xFF5D4037),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editProject),
          IconButton(icon: const Icon(Icons.delete), onPressed: _confirmDelete),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _showTaskDialog(),
          backgroundColor: const Color(0xFFD4AF37),
          child: const Icon(Icons.add)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.project.description, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 16)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text("Límite: ${DateFormat('dd/MM/yyyy').format(widget.project.deadline)}", style: const TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: widget.project.tasks.isEmpty
                ? const Center(child: Text("Esta gesta aún no tiene tareas asignadas."))
                : ListView.builder(
                    itemCount: widget.project.tasks.length,
                    itemBuilder: (context, index) {
                      Task t = widget.project.tasks[index];
                      return Card(
                        child: Column(
                          children: [
                            CheckboxListTile(
                              title: Text(t.title, style: TextStyle(decoration: t.isCompleted ? TextDecoration.lineThrough : null, fontWeight: t.priority == TaskPriority.high ? FontWeight.bold : FontWeight.normal)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (t.description != null && t.description!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4.0),
                                      child: Text(t.description!, style: const TextStyle(fontSize: 11, color: Colors.black87, fontStyle: FontStyle.italic)),
                                    ),
                                  if (t.deadline != null)
                                    Text("Vence: ${DateFormat('dd/MM').format(t.deadline!)}", style: const TextStyle(fontSize: 10, color: Colors.redAccent)),
                                  
                                  // Barra de progreso de subtareas
                                  if (t.subtasks.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: LinearProgressIndicator(
                                        value: t.subtasks.where((s) => s.isCompleted).length / t.subtasks.length,
                                        backgroundColor: Colors.brown[100],
                                        color: Colors.green,
                                        minHeight: 4,
                                      ),
                                    ),
                                ],
                              ),
                              isThreeLine: (t.description != null && t.description!.isNotEmpty) || (t.deadline != null) || t.subtasks.isNotEmpty,
                              value: t.isCompleted,
                              activeColor: const Color(0xFF2E7D32),
                              onChanged: (val) => _toggleTask(t, val),
                              secondary: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
                                    onPressed: () => _showTaskDialog(taskToEdit: t),
                                  ),
                                  IconButton(
                                      icon: const Icon(Icons.delete, size: 20, color: Colors.grey),
                                      onPressed: () {
                                        setState(() {
                                          widget.project.tasks.removeAt(index);
                                        });
                                        context.read<TaskProvider>().updateProjectData();
                                      }),
                                ],
                              ),
                            ),
                            
                            // [MEJORA] Renderizar Subtareas
                            if (t.subtasks.isNotEmpty && !t.isCompleted)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                                child: Column(
                                  children: t.subtasks.map((sub) => Row(
                                    children: [
                                      SizedBox(
                                        width: 24, height: 24,
                                        child: Checkbox(
                                          value: sub.isCompleted,
                                          onChanged: (v) {
                                            setState(() {
                                              sub.isCompleted = v!;
                                              context.read<TaskProvider>().updateProjectData();
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(sub.title, style: TextStyle(fontSize: 12, decoration: sub.isCompleted ? TextDecoration.lineThrough : null, color: Colors.grey[700]))),
                                    ],
                                  )).toList(),
                                ),
                              )
                          ],
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}