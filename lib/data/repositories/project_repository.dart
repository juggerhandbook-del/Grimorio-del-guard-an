import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';

/// El Repositorio es el puente entre la lógica de la app y el almacenamiento físico.
/// Su única responsabilidad es guardar y cargar los datos en crudo.
class ProjectRepository {
  // Una clave única para que SharedPreferences sepa dónde guardar los datos de los proyectos.
  static const _projectsKey = 'grimorio_projects_data_v1';

  /// Guarda la lista completa de proyectos en SharedPreferences.
  /// Convierte la lista de objetos ProjectModel a un único string en formato JSON.
  Future<void> saveProjects(List<ProjectModel> projects) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> projectMaps = projects.map((p) => p.toMap()).toList();
      final String encodedData = json.encode(projectMaps);
      await prefs.setString(_projectsKey, encodedData);
    } catch (e) {
      // En una app real, aquí se registraría el error en un servicio de logging.
      print('Error al guardar proyectos: $e');
    }
  }

  /// Carga la lista de proyectos desde SharedPreferences.
  /// Lee el string JSON y lo convierte de nuevo en una lista de objetos ProjectModel.
  Future<List<ProjectModel>> loadProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? projectsJson = prefs.getString(_projectsKey);

      if (projectsJson == null || projectsJson.isEmpty) {
        return []; // Si no hay datos guardados, devuelve una lista vacía.
      }

      final List<dynamic> decodedList = json.decode(projectsJson);
      return decodedList.map((jsonMap) => ProjectModel.fromMap(jsonMap)).toList();
    } catch (e) {
      print('Error al cargar proyectos: $e');
      return []; // En caso de error en la decodificación, devuelve una lista vacía para no romper la app.
    }
  }
}