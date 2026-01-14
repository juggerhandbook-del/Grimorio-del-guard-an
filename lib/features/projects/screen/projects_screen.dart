import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart'; // Mantengo tus colores personalizados
import '../../../logic/project_provider.dart';
import '../../../data/models/project_model.dart'; // Necesario para el diálogo de confirmación
import '../widgets/project_card.dart';
import 'project_detail_screen.dart';

class ProjectsScreen extends StatelessWidget { // ¡MODIFICADO! Convertido a StatelessWidget
  const ProjectsScreen({super.key});

  // El método para mostrar el diálogo ahora es parte del StatelessWidget
  void _showAddProjectDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedStat; // Variable para guardar la estadística seleccionada

    showDialog(
      context: context,
      // Usamos StatefulBuilder para manejar el estado del Dropdown dentro del diálogo
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.creamParchment,
            title: const Text("Nueva Gesta Épica", style: TextStyle(color: AppColors.brownLeather, fontFamily: 'Cinzel')),
            content: SingleChildScrollView( // Para evitar overflow si el teclado aparece
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Título")),
                  const SizedBox(height: 10),
                  TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Descripción")),
                  const SizedBox(height: 20),
                  // ¡NUEVO! Dropdown para seleccionar la Esencia de la Saga
                  DropdownButtonFormField<String>(
                    value: selectedStat,
                    hint: const Text("Esencia de la Saga (Stat)"),
                    items: ['FUERZA', 'DESTREZA', 'CONSTITUCIÓN', 'INTELIGENCIA', 'SABIDURÍA', 'CARISMA']
                        .map((stat) => DropdownMenuItem(value: stat, child: Text(stat)))
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedStat = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
              ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    // ¡CORRECCIÓN CLAVE! Usamos parámetros nombrados como espera el provider.
                    context.read<ProjectProvider>().addProject(
                      title: titleCtrl.text,
                      description: descCtrl.text,
                      associatedStat: selectedStat, // Pasamos la estadística seleccionada
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("CREAR"),
              ),
            ],
          );
        },
      ),
    );
  }

  // El método para confirmar el borrado también es parte del StatelessWidget
  Future<void> _confirmDeleteProject(BuildContext context, ProjectModel project) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar Borrado"),
        content: Text("¿Estás seguro de que quieres borrar la gesta \"${project.title}\" y todo su progreso?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Sí, Borrar")),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      context.read<ProjectProvider>().deleteProject(project.id);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        onPressed: () => _showAddProjectDialog(context),
        child: const Icon(Icons.add),
      ),
      body: projectProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : projects.isEmpty
          ? Center(
              child: Text(
                "No hay gestas activas.\nComienza una nueva aventura.",
                textAlign: TextAlign.center,
                // ¡CORRECCIÓN! Runa obsoleta reemplazada. 0.5 de opacidad es 128 de alpha.
                style: TextStyle(color: AppColors.brownLeather.withAlpha(128)),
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
                  onDelete: () => _confirmDeleteProject(context, project),
                );
              },
            ),
    );
  }
}