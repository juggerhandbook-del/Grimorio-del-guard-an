// lib/logic/task_provider.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/date_helpers.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import '../data/services/notification_service.dart';
import '../data/services/widget_service.dart'; 
import 'game_provider.dart';

enum ActionScope { single, allFuture }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository = TaskRepository();
  final Uuid _uuid = const Uuid();
  final GameProvider _gameProvider;

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  TaskProvider(this._gameProvider);

  final List<CategoryModel> categories = [
    CategoryModel(id: 'work', name: 'Trabajo', colorValue: Colors.blue.toARGB32()),
    CategoryModel(id: 'personal', name: 'Personal', colorValue: Colors.green.toARGB32()),
    CategoryModel(id: 'health', name: 'Salud', colorValue: Colors.red.toARGB32()),
    CategoryModel(id: 'study', name: 'Estudio', colorValue: Colors.orange.toARGB32()),
  ];

  void _syncWidget() {
    try {
      final tasksMap = _tasks.map((t) => t.toMap()).toList();
      WidgetService.updateWidget(tasksMap);
    } catch (e) {
      log("Error sincronizando Widget: $e");
    }
  }

  Future<void> loadTasks() async {
    _tasks = await _repository.loadTasks();
    notifyListeners();
    _syncWidget();
  }

  Future<bool> completeTask(String taskId, DateTime date) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;
    TaskModel task = _tasks[index];
    
    if (task.isCompleted) {
      if (task.type == TaskType.habit && !DateHelpers.isSameDay(task.date, date)) {
        // Es un nuevo día
      } else {
        return false;
      }
    }

    NotificationService().cancelNotification(task.id.hashCode);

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
          bool isNowCompleted = newCount >= task.habitTargetCount;
          
          task = task.copyWith(
              habitCurrentCount: newCount,
              isCompleted: isNowCompleted,
              completedAt: now,
              streak: isNowCompleted ? task.streak + 1 : task.streak,
          );
        }
        break;
    }

    _tasks[index] = task;
    _grantOrbReward(task);
    _checkForPerfectionBonus(date);

    notifyListeners();
    await _save();
    _syncWidget();
    
    return true;
  }

  Future<void> addTask({ 
    required String title, 
    required String description, 
    required DateTime date, 
    required TaskType type, 
    required TaskDifficulty difficulty, 
    String? categoryId, 
    List<int>? recurringDays, 
    int habitTargetCount = 1, 
    String? associatedStat,
    bool hasSpecificTime = false,
  }) async {
    
    void schedule(TaskModel task) {
      if (task.hasSpecificTime) {
        NotificationService().scheduleTaskNotification(
          id: task.id.hashCode,
          title: "Misión Pendiente: ${task.title}",
          body: "El Grimorio te recuerda que es hora de actuar.",
          scheduledDate: task.date,
          advanceNotice: const Duration(minutes: 15), 
        );
      }
    }
    
    // 🔥 Guardamos el momento exacto de creación para todas las tareas
    final DateTime creationTime = DateTime.now();

    switch (type) {
      case TaskType.single: 
        final task = TaskModel(
          id: _uuid.v4(), 
          title: title, 
          description: description, 
          date: date, 
          type: type, 
          difficulty: difficulty, 
          categoryId: categoryId, 
          associatedStat: associatedStat,
          hasSpecificTime: hasSpecificTime,
          createdAt: creationTime, // 🔥 Inyectado aquí
        );
        _tasks.add(task);
        schedule(task); 
        break;

      case TaskType.recurring:
        final recurringId = _uuid.v4();
        for (int i = 0; i < 90; i++) {
          final futureDate = date.add(Duration(days: i));
          final specificDate = DateTime(
            futureDate.year, futureDate.month, futureDate.day, 
            date.hour, date.minute
          );

          if (recurringDays!.contains(futureDate.weekday)) { 
            final task = TaskModel(
              id: _uuid.v4(), 
              title: title, 
              description: description, 
              date: specificDate, 
              type: type, 
              difficulty: difficulty, 
              categoryId: categoryId, 
              recurringId: recurringId, 
              recurringDays: recurringDays, 
              associatedStat: associatedStat,
              hasSpecificTime: hasSpecificTime,
              createdAt: creationTime, // 🔥 Inyectado aquí
            );
            _tasks.add(task);
            schedule(task); 
          }
        }
        break;

      case TaskType.habit: 
        final task = TaskModel(
          id: _uuid.v4(), 
          title: title, 
          description: description, 
          date: date, 
          type: type, 
          difficulty: difficulty, 
          categoryId: categoryId, 
          habitTargetCount: habitTargetCount, 
          associatedStat: associatedStat,
          hasSpecificTime: hasSpecificTime,
          createdAt: creationTime, // 🔥 Inyectado aquí
        );
        _tasks.add(task);
        schedule(task); 
        break;
    }
    notifyListeners();
    await _save();
    _syncWidget();
  }

  Future<void> updateTask(TaskModel updatedTask, ActionScope scope) async {
    void reschedule(TaskModel task) {
      NotificationService().cancelNotification(task.id.hashCode);
      if (task.hasSpecificTime) {
        NotificationService().scheduleTaskNotification(
          id: task.id.hashCode,
          title: "Misión Actualizada: ${task.title}",
          body: "El Grimorio te recuerda tu compromiso.",
          scheduledDate: task.date,
          advanceNotice: const Duration(minutes: 15),
        );
      }
    }

    if (updatedTask.type == TaskType.recurring && scope == ActionScope.allFuture) {
      final tasksToUpdate = _tasks.where((t) => t.recurringId == updatedTask.recurringId && !t.date.isBefore(updatedTask.date)).toList();
      for (var task in tasksToUpdate) {
        task.title = updatedTask.title;
        task.description = updatedTask.description;
        task.difficulty = updatedTask.difficulty;
        task.categoryId = updatedTask.categoryId;
        task.associatedStat = updatedTask.associatedStat;
        task.hasSpecificTime = updatedTask.hasSpecificTime; 
        
        task.date = DateTime(
          task.date.year, task.date.month, task.date.day,
          updatedTask.date.hour, updatedTask.date.minute
        );

        reschedule(task); 
      }
    } else {
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        reschedule(updatedTask); 
      }
    }
    notifyListeners();
    await _save();
    _syncWidget();
  }

  Future<void> deleteTask(TaskModel task, ActionScope scope) async {
    if (task.type == TaskType.recurring && scope == ActionScope.allFuture) {
      final tasksToRemove = _tasks.where((t) => t.recurringId == task.recurringId && !t.date.isBefore(task.date));
      for (var t in tasksToRemove) {
        NotificationService().cancelNotification(t.id.hashCode);
      }
      _tasks.removeWhere((t) => t.recurringId == task.recurringId && !t.date.isBefore(task.date));
    } else {
      NotificationService().cancelNotification(task.id.hashCode);
      _tasks.removeWhere((t) => t.id == task.id);
    }
    notifyListeners();
    await _save();
    _syncWidget();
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

  Future<void> _save() async {
    await _repository.saveTasks(_tasks);
    if (_gameProvider.hasCharacter) {
      await _gameProvider.save();
    }
  }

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
      return CategoryModel(id: 'none', name: 'General', colorValue: Colors.grey.toARGB32());
    }
    return categories.firstWhere(
      (cat) => cat.id == categoryId, 
      orElse: () => CategoryModel(id: 'none', name: 'General', colorValue: Colors.grey.toARGB32())
    );
  }
}