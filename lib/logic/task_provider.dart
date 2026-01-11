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

  final List<CategoryModel> categories = [
    CategoryModel(id: 'work', name: 'Trabajo', colorValue: Colors.blue.value),
    CategoryModel(id: 'personal', name: 'Personal', colorValue: Colors.green.value),
    CategoryModel(id: 'health', name: 'Salud', colorValue: Colors.red.value),
    CategoryModel(id: 'study', name: 'Estudio', colorValue: Colors.orange.value),
  ];

  void loadTasks() {
    _tasks = _repository.getTasks();
    notifyListeners();
  }
  
  // --- MÉTODO 'getTasksByDate' MEJORADO Y A PRUEBA DE BALAS ---
  List<TaskModel> getTasksByDate(DateTime date) {
    // Creamos una fecha "limpia" (sin hora) para las comparaciones
    final cleanDate = DateTime(date.year, date.month, date.day);

    return _tasks.where((task) {
      switch (task.type) {
        case TaskType.single:
          // Compara solo día, mes y año usando nuestro helper robusto
          return DateHelpers.isSameDay(task.date, date);
          
        case TaskType.recurring:
          // La fecha de inicio de la recurrencia (también sin hora)
          final startDate = DateTime(task.date.year, task.date.month, task.date.day);
          
          // La tarea se muestra si:
          // 1. El día de la semana coincide.
          // 2. La fecha seleccionada es igual o posterior a la fecha de inicio.
          return task.recurringDays!.contains(date.weekday) && 
                 !cleanDate.isBefore(startDate);

        case TaskType.habit:
          // Los hábitos se muestran siempre
          return true;
          
        default:
          return false;
      }
    }).toList();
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
  }) async {
    switch (type) {
      case TaskType.single:
        _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId));
        break;
      case TaskType.recurring:
        final recurringId = _uuid.v4();
        for (int i = 0; i < 28; i++) {
          final futureDate = date.add(Duration(days: i));
          if (recurringDays!.contains(futureDate.weekday)) {
            _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: futureDate, type: type, difficulty: difficulty, categoryId: categoryId, recurringId: recurringId, recurringDays: recurringDays));
          }
        }
        break;
      case TaskType.habit:
        _tasks.add(TaskModel(id: _uuid.v4(), title: title, description: description, date: date, type: type, difficulty: difficulty, categoryId: categoryId, habitTargetCount: habitTargetCount));
        break;
    }
    
    notifyListeners();
    await _save();
  }

  Future<void> updateTask(TaskModel updatedTask, ActionScope scope) async {
    if (updatedTask.type == TaskType.recurring && scope == ActionScope.allFuture) {
      final tasksToUpdate = _tasks.where((t) => 
        t.recurringId == updatedTask.recurringId && !t.date.isBefore(updatedTask.date)
      ).toList();

      for (var task in tasksToUpdate) {
        task.title = updatedTask.title;
        task.description = updatedTask.description;
        task.difficulty = updatedTask.difficulty;
        task.categoryId = updatedTask.categoryId;
      }
    } else {
      final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
      }
    }

    notifyListeners();
    await _save();
  }

  Future<bool> completeTask(String taskId, DateTime date) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;

    final task = _tasks[index];
    switch (task.type) {
      case TaskType.single:
      case TaskType.recurring:
        if (task.isCompleted) return false;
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
    return true;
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
}