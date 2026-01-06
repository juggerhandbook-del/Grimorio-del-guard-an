import 'package:flutter/material.dart';
import '../data/models/task_model.dart';
import '../data/models/project_model.dart';
import '../data/models/habit_model.dart';
import '../data/repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repo = TaskRepository();

  Map<DateTime, List<Task>> _events = {};
  List<Project> _projects = [];
  List<Habit> _habits = [];
  List<String> _categories = [];

  Map<DateTime, List<Task>> get events => _events;
  List<Project> get projects => _projects;
  List<Habit> get habits => _habits;
  List<String> get categories => _categories;

  Future<void> loadTasks() async {
    _events = await _repo.loadTasks();
    _projects = await _repo.loadProjects();
    _habits = await _repo.loadHabits();
    _categories = await _repo.loadCategories();
    
    for (var h in _habits) h.checkReset();
    
    notifyListeners();
  }

  // --- TAREAS SIMPLES ---
  void addTask(DateTime date, Task task) {
    DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    if (_events[normalizedDate] == null) {
      _events[normalizedDate] = [];
    }
    _events[normalizedDate]!.add(task);
    _repo.saveTasks(_events);
    notifyListeners();
  }

  void updateTaskStatus(Task task, bool isCompleted) {
    task.isCompleted = isCompleted;
    task.completedDate = isCompleted ? DateTime.now() : null;
    _repo.saveTasks(_events);
    notifyListeners();
  }

  void deleteTask(DateTime date, Task task) {
    _events.forEach((key, list) {
      if (list.contains(task)) {
        list.remove(task);
      }
    });
    // Limpiar días vacíos si quieres
    _events.removeWhere((key, value) => value.isEmpty);
    
    _repo.saveTasks(_events);
    notifyListeners();
  }

  // --- [NUEVO] MÉTODOS PARA SERIES (RECURRENTES) ---

  // Borrar esta y las futuras
  void deleteTaskSeries(String recurringId, DateTime startFromDate) {
    DateTime start = DateTime(startFromDate.year, startFromDate.month, startFromDate.day);

    _events.forEach((date, list) {
      // Si la fecha es igual o posterior a la seleccionada
      if (!date.isBefore(start)) {
        list.removeWhere((t) => t.recurringId == recurringId);
      }
    });
    
    // Limpiamos listas vacías
    _events.removeWhere((key, value) => value.isEmpty);
    
    _repo.saveTasks(_events);
    notifyListeners();
  }

  // Editar esta y las futuras
  void updateTaskSeries(String recurringId, Task updatedTemplate, DateTime startFromDate) {
    DateTime start = DateTime(startFromDate.year, startFromDate.month, startFromDate.day);

    _events.forEach((date, list) {
      if (!date.isBefore(start)) {
        for (var t in list) {
          if (t.recurringId == recurringId) {
            t.title = updatedTemplate.title;
            t.category = updatedTemplate.category;
            t.priority = updatedTemplate.priority;
            t.time = updatedTemplate.time;
            t.durationMinutes = updatedTemplate.durationMinutes;
            t.description = updatedTemplate.description;
            // No cambiamos repeatDays ni recurringId para no romper la serie
          }
        }
      }
    });
    _repo.saveTasks(_events);
    notifyListeners();
  }

  // --- PROYECTOS ---
  void addProject(Project project) {
    _projects.add(project);
    _repo.saveProjects(_projects);
    notifyListeners();
  }

  void updateProjectData() {
    _repo.saveProjects(_projects);
    notifyListeners();
  }

  void deleteProject(Project project) {
    _projects.remove(project);
    _repo.saveProjects(_projects);
    notifyListeners();
  }

  // --- HÁBITOS ---
  void addHabit(Habit habit) {
    _habits.add(habit);
    _repo.saveHabits(_habits);
    notifyListeners();
  }
  
  void updateHabit(Habit habit) {
    _repo.saveHabits(_habits);
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    _repo.saveHabits(_habits);
    notifyListeners();
  }

  // --- CATEGORÍAS ---
  void addCategory(String category) {
    if (!_categories.contains(category)) {
      _categories.add(category);
      _repo.saveCategories(_categories);
      notifyListeners();
    }
  }
  
  void removeCategory(String category) {
    _categories.remove(category);
    _repo.saveCategories(_categories);
    notifyListeners();
  }
}