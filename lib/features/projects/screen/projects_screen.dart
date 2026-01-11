import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/project_provider.dart';
import '../widgets/project_card.dart';
import 'project_detail_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().loadProjects();
    });
  }

  void _showAddProjectDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: const Text("Nueva Gesta Épica", style: TextStyle(color: AppColors.brownLeather)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Título")),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Descripción")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                context.read<ProjectProvider>().addProject(titleCtrl.text, descCtrl.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text("CREAR"),
          ),
        ],
      ),
    );
  }

  // --- NUEVO: MÉTODO PARA CONFIRMAR BORRADO ---
  Future<void> _confirmDeleteProject(String projectId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar Borrado"),
        content: const Text("¿Estás seguro de que quieres borrar esta gesta y todo su progreso?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Sí, Borrar")),
        ],
      ),
    );

    if (confirm == true && mounted) {
      context.read<ProjectProvider>().deleteProject(projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- CORRECCIÓN CLAVE: Usamos 'watch' para escuchar los cambios ---
    final projectProvider = context.watch<ProjectProvider>();
    final projects = projectProvider.projects;

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        title: const Text("Libro de Gestas"),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        onPressed: _showAddProjectDialog,
        child: const Icon(Icons.add),
      ),
      body: projects.isEmpty
          ? Center(
              child: Text(
                "No hay gestas activas.\nComienza una nueva aventura.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.brownLeather.withOpacity(0.5)),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: projects.length,
              itemBuilder: (ctx, index) {
                final project = projects[index];
                return ProjectCard(
                  project: project,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailScreen(projectId: project.id),
                      ),
                    );
                  },
                  // --- CORRECCIÓN CLAVE: LLAMAMOS AL DIÁLOGO DE CONFIRMACIÓN ---
                  onDelete: () => _confirmDeleteProject(project.id),
                );
              },
            ),
    );
  }
}