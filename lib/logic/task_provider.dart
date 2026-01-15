import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/date_helpers.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart'; 

enum ActionScope { single, allFuture }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository = TaskRepository();
  final Uuid _uuid = const Uuid();

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  // Corrección: Usamos .toARGB32() para evitar advertencias de 'deprecated'
  final List<CategoryModel> categories = [
    CategoryModel(id: 'work', name: 'Trabajo', colorValue: Colors.blue.toARGB32()),
    CategoryModel(id: 'personal', name: 'Personal', colorValue: Colors.green.toARGB32()),
    CategoryModel(id: 'health', name: 'Salud', colorValue: Colors.red.toARGB32()),
    CategoryModel(id: 'study', name: 'Estudio', colorValue: Colors.orange.toARGB32()),
  ];

  Future<void> loadTasks() async {
    _tasks = await _repository.loadTasks();
    notifyListeners();
  }
  
  List<TaskModel> getTasksByDate(DateTime date) {
    final tasksForDay = _tasks.where((task) {
      switch (task.type) {
        case TaskType.single:
        case TaskType.recurring:
          return DateHelpers.isSameDay(task.date, date);
        case TaskType.habit:
          return true;
      }
    }).map((task) {
      if (task.type == TaskType.habit && !DateHelpers.isSameDay(task.date, date)) {
        return task.copyWith(
          isCompleted: false,
          habitCurrentCount: 0,
        );
      }
      return task;
    }).toList();

    tasksForDay.sort((a, b) => a.date.compareTo(b.date));

    return tasksForDay;
  }

  // --- CUERPO COMPLETO DE LOS MÉTODOS ---

  Future<void> addTask({
    required String title, required String description, required DateTime date,
    required TaskType type, required TaskDifficulty difficulty,
    String? categoryId, List<int>? recurringDays,
    int habitTargetCount = 1, String? associatedStat,
  }) async {
    switch (type) {
      case TaskType.single:
        _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId, associatedStat: associatedStat));
        break;
      case TaskType.recurring:
        final recurringId = _uuid.v4();
        for (int i = 0; i < 90; i++) {
          final futureDate = date.add(Duration(days: i));
          if (recurringDays!.contains(futureDate.weekday)) {
            _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: futureDate, type: type, difficulty: difficulty, categoryId: categoryId, recurringId: recurringId, recurringDays: recurringDays, associatedStat: associatedStat));
          }
        }
        break;
      case TaskType.habit:
        _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId, habitTargetCount: habitTargetCount, associatedStat: associatedStat));
        break;
    }
    notifyListeners();
    await _save();
  }

  Future<void> updateTask(TaskModel updatedTask, ActionScope scope) async {
    if (updatedTask.type == TaskType.recurring && scope == ActionScope.allFuture) {
      final tasksToUpdate = _tasks.where((t) => t.recurringId == updatedTask.recurringId && !t.date.isBefore(updatedTask.date)).toList();
      for (var task in tasksToUpdate) {
        task.title = updatedTask.title;
        task.description = updatedTask.description;
        task.difficulty = updatedTask.difficulty;
        task.categoryId = updatedTask.categoryId;
        task.associatedStat = updatedTask.associatedStat;
      }
    } else {
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) _tasks[index] = updatedTask;
    }
    notifyListeners();
    await _save();
  }

  // CORRECCIÓN: Implementación completa para resolver el error
  Future<bool> completeTask(String taskId, DateTime date) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;

    final task = _tasks[index];
    switch (task.type) {
      case TaskType.single:
      case TaskType.recurring:
        if (task.isCompleted) return false; // Evita ganar XP múltiples veces
        task.isCompleted = true;
        break;
      case TaskType.habit:
        if (!DateHelpers.isSameDay(task.date, date)) {
          task.habitCurrentCount = 0;
          task.isCompleted = false;
          task.date = date;
        }
        if (task.habitCurrentCount < task.habitTargetCount) {
          task.habitCurrentCount++;
        }
        task.isCompleted = task.habitCurrentCount >= task.habitTargetCount;
        break;
    }
    
    notifyListeners();
    await _save();
    return true; // Devuelve true para indicar que la operación fue exitosa
  }
  
  Future<void> deleteTask(TaskModel task, ActionScope scope) async {
    if (task.type == TaskType.recurring && scope == ActionScope.allFuture) {
      _tasks.removeWhere((t) => t.recurringId == task.recurringId && !t.date.isBefore(task.date));
    } else {
      _tasks.removeWhere((t) => t.id == task.id);
    }
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    await _repository.saveTasks(_tasks);
  }

  // --- MÉTODOS ESTADÍSTICOS ---
  List<int> getWeeklyStats() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    List<int> weeklyData = [];

    for (int i = 0; i < 7; i++) {
      final targetDate = startOfWeek.add(Duration(days: i));
      
      final completedCount = _tasks.where((t) {
        final isSameDate = t.date.year == targetDate.year && 
                           t.date.month == targetDate.month && 
                           t.date.day == targetDate.day;
        return isSameDate && t.isCompleted;
      }).length;

      weeklyData.add(completedCount);
    }
    return weeklyData;
  }

  Map<DateTime, int> getHeatMapData() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 29));
    
    Map<DateTime, int> heatMap = {};

    for (int i = 0; i < 30; i++) {
      final targetDate = startDate.add(Duration(days: i));
      final cleanDate = DateTime(targetDate.year, targetDate.month, targetDate.day);
      
      final count = _tasks.where((t) {
        return t.date.year == targetDate.year && 
               t.date.month == targetDate.month && 
               t.date.day == targetDate.day && 
               t.isCompleted;
      }).length;

      heatMap[cleanDate] = count;
    }
    return heatMap;
  }
}