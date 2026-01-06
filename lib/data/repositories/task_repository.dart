import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../models/project_model.dart';
import '../models/habit_model.dart';

class TaskRepository {
  static const String _tasksKey = 'grimorio_tasks_v5';
  static const String _projectsKey = 'grimorio_projects_list_v1';
  static const String _habitsKey = 'grimorio_habits_v2';
  static const String _categoriesKey = 'grimorio_projects';

  // --- TAREAS ---
  Future<void> saveTasks(Map<DateTime, List<Task>> events) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> stringMap = events.map((key, value) =>
        MapEntry(key.toIso8601String(), value.map((t) => t.toJson()).toList()));
    await prefs.setString(_tasksKey, jsonEncode(stringMap));
  }

  Future<Map<DateTime, List<Task>>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_tasksKey);
    if (data != null) {
      Map<String, dynamic> decoded = jsonDecode(data);
      return decoded.map((key, value) {
        var list = List<Task>.from((value as List).map((item) => Task.fromJson(item)));
        return MapEntry(DateTime.parse(key), list);
      });
    }
    return {};
  }

  // --- PROYECTOS ---
  Future<void> saveProjects(List<Project> projects) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = projects.map((p) => p.toJson()).toList();
    await prefs.setString(_projectsKey, jsonEncode(jsonList));
  }

  Future<List<Project>> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_projectsKey);
    if (data != null) {
      List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => Project.fromJson(item)).toList();
    }
    return [];
  }

  // --- HÁBITOS ---
  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = habits.map((h) => h.toJson()).toList();
    await prefs.setString(_habitsKey, jsonEncode(jsonList));
  }

  Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_habitsKey);
    if (data != null) {
      List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => Habit.fromJson(item)).toList();
    }
    return [];
  }

  // --- CATEGORÍAS ---
  Future<void> saveCategories(List<String> categories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_categoriesKey, jsonEncode(categories));
  }

  Future<List<String>> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_categoriesKey);
    if (data != null) {
      return List<String>.from(jsonDecode(data));
    }
    return ["General", "Trabajo", "Estudios", "Salud"];
  }
}