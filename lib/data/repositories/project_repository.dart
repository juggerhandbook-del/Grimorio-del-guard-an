import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_model.dart';

class ProjectRepository {
  static const _projectsKey = 'grimorio_projects_data_v1';

  Future<void> saveProjects(List<ProjectModel> projects) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> projectMaps = projects.map((p) => p.toMap()).toList();
      final String encodedData = json.encode(projectMaps);
      await prefs.setString(_projectsKey, encodedData);
    } catch (e) {
      // Silenciamos el print para un código más limpio
    }
  }

  Future<List<ProjectModel>> loadProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? projectsJson = prefs.getString(_projectsKey);
      if (projectsJson == null) return [];

      final List<dynamic> decodedList = json.decode(projectsJson);
      return decodedList.map((jsonMap) => ProjectModel.fromMap(jsonMap)).toList();
    } catch (e) {
      // Silenciamos el print
      return [];
    }
  }
}