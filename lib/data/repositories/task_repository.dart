import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class TaskRepository {
  static const _tasksKey = 'grimorio_tasks_data_v1';

  Future<void> saveTasks(List<TaskModel> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> taskMaps = tasks.map((t) => t.toMap()).toList();
      final String encodedData = json.encode(taskMaps);
      await prefs.setString(_tasksKey, encodedData);
    } catch (e) {
      // Manejo de errores silencioso para producción
    }
  }

  Future<List<TaskModel>> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? tasksJson = prefs.getString(_tasksKey);
      if (tasksJson == null) {
        return [];
      }

      final List<dynamic> decodedList = json.decode(tasksJson);
      return decodedList.map((jsonMap) => TaskModel.fromMap(jsonMap)).toList();
    } catch (e) {
      return [];
    }
  }
}