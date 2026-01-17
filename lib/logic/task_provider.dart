// lib/logic/task_provider.dart

import 'dart:developer'; // Usaremos log en lugar de print
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/date_helpers.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import 'game_provider.dart';

enum ActionScope { single, allFuture }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository = TaskRepository();
  final Uuid _uuid = const Uuid();
  final GameProvider _gameProvider;

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  TaskProvider(this._gameProvider);

  // --- CORRECCIÓN: Usamos .value que es la forma moderna ---
  final List<CategoryModel> categories = [
    CategoryModel(id: 'work', name: 'Trabajo', colorValue: Colors.blue.value),
    CategoryModel(id: 'personal', name: 'Personal', colorValue: Colors.green.value),
    CategoryModel(id: 'health', name: 'Salud', colorValue: Colors.red.value),
    CategoryModel(id: 'study', name: 'Estudio', colorValue: Colors.orange.value),
  ];

  Future<void> loadTasks() async {
    _tasks = await _repository.loadTasks();
    notifyListeners();
  }
  
  Future<bool> completeTask(String taskId, DateTime date) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;
    
    TaskModel task = _tasks[index];
    if (task.isCompleted) return false;

    final now = DateTime.now();
    switch (task.type) {
      case TaskType.single:
      case TaskType.recurring:
        task = task.copyWith(isCompleted: true, completedAt: now);
        break;
      case TaskType.habit:
        if (!DateHelpers.isSameDay(task.date, date)) {
          task = task.copyWith(habitCurrentCount: 0, isCompleted: false, date: date);
        }
        int newCount = task.habitCurrentCount + 1;
        if (newCount <= task.habitTargetCount) {
          task = task.copyWith(
              habitCurrentCount: newCount,
              isCompleted: newCount >= task.habitTargetCount,
              completedAt: now);
        }
        break;
    }
    
    _tasks[index] = task;

    _grantOrbReward(task);
    _checkForPerfectionBonus(date);
    
    notifyListeners();
    await _save();
    return true;
  }
  
  void _grantOrbReward(TaskModel completedTask) {
    _gameProvider.checkAndUpdateDailyStreak();

    int baseOrbs = 0;
    switch (completedTask.difficulty) {
      case TaskDifficulty.easy: baseOrbs = 1; break;
      case TaskDifficulty.medium: baseOrbs = 3; break;
      case TaskDifficulty.hard: baseOrbs = 5; break;
    }

    int streak = _gameProvider.character?.dailyStreak ?? 1;
    double streakMultiplier = 1.0 + ((streak - 1) * 0.1).clamp(0.0, 0.5);

    int finalOrbs = (baseOrbs * streakMultiplier).round();
    if (finalOrbs > 0) {
      _gameProvider.addOrbs(finalOrbs);
    }
  }

  void _checkForPerfectionBonus(DateTime date) {
    final remainingTasks = getTasksByDate(date).where((t) => !t.isCompleted);
    
    if (remainingTasks.isEmpty) {
      log("¡BONUS DE PERFECCIÓN! Todas las tareas del día completadas.");
      _gameProvider.addOrbs(10);
    }
  }
  
  // --- CORRECCIÓN en _save ---
  Future<void> _save() async {
    // Primero guardamos el estado de las tareas
    await _repository.saveTasks(_tasks);
    // Luego, pedimos al GameProvider que guarde el estado del personaje (que ahora tiene más orbes)
    if (_gameProvider.hasCharacter) {
      await _gameProvider.save();
    }
  }
  
  // --- RESTO DEL ARCHIVO (sin errores críticos, solo se eliminan las advertencias) ---

  List<TaskModel> getTasksByDate(DateTime date) {
    final tasksForDay = _tasks.where((task) {
      switch (task.type) {
        case TaskType.single: case TaskType.recurring: return DateHelpers.isSameDay(task.date, date);
        case TaskType.habit: return true;
      }
    }).map((task) {
      if (task.type == TaskType.habit && !DateHelpers.isSameDay(task.date, date)) {
        return task.copyWith(isCompleted: false, habitCurrentCount: 0);
      }
      return task;
    }).toList();
    tasksForDay.sort((a, b) => a.date.compareTo(b.date));
    return tasksForDay;
  }
  
  Future<void> addTask({ required String title, required String description, required DateTime date, required TaskType type, required TaskDifficulty difficulty, String? categoryId, List<int>? recurringDays, int habitTargetCount = 1, String? associatedStat }) async {
     switch (type) {
      case TaskType.single: _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId, associatedStat: associatedStat)); break;
      case TaskType.recurring:
        final recurringId = _uuid.v4();
        for (int i = 0; i < 90; i++) {
          final futureDate = date.add(Duration(days: i));
          if (recurringDays!.contains(futureDate.weekday)) { _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: futureDate, type: type, difficulty: difficulty, categoryId: categoryId, recurringId: recurringId, recurringDays: recurringDays, associatedStat: associatedStat)); }
        }
        break;
      case TaskType.habit: _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId, habitTargetCount: habitTargetCount, associatedStat: associatedStat)); break;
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
  
  Future<void> deleteTask(TaskModel task, ActionScope scope) async {
    if (task.type == TaskType.recurring && scope == ActionScope.allFuture) {
      _tasks.removeWhere((t) => t.recurringId == task.recurringId && !t.date.isBefore(task.date));
    } else {
      _tasks.removeWhere((t) => t.id == task.id);
    }
    notifyListeners();
    await _save();
  }

  List<int> getWeeklyStats() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    List<int> weeklyData = List.filled(7, 0);
    final completedThisWeek = _tasks.where((t) => t.isCompleted && t.completedAt != null && t.completedAt!.isAfter(weekStartDay.subtract(const Duration(seconds: 1))));
    for (final task in completedThisWeek) { weeklyData[task.completedAt!.weekday - 1]++; }
    return weeklyData;
  }

  Map<DateTime, int> getHeatMapData() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final Map<DateTime, int> heatMap = {};
    final completedTasksThisMonth = _tasks.where((task) {
      if (!task.isCompleted || task.completedAt == null) return false;
      return task.completedAt!.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) && task.completedAt!.isBefore(lastDayOfMonth.add(const Duration(days: 1)));
    });
    for (final task in completedTasksThisMonth) {
      final cleanDate = DateTime(task.completedAt!.year, task.completedAt!.month, task.completedAt!.day);
      heatMap.update(cleanDate, (count) => count + 1, ifAbsent: () => 1);
    }
    return heatMap;
  }

  TaskModel? get dailyFocusTask {
    final today = DateTime.now();
    final tasksForToday = getTasksByDate(today);
    try {
      return tasksForToday.firstWhere((task) => !task.isCompleted);
    } catch (e) {
      return null;
    }
  }

  CategoryModel getCategoryById(String? categoryId) {
    if (categoryId == null) {
      return CategoryModel(id: 'none', name: 'General', colorValue: Colors.grey.value);
    }
    return categories.firstWhere((cat) => cat.id == categoryId, orElse: () => CategoryModel(id: 'none', name: 'General', colorValue: Colors.grey.value));
  }
}