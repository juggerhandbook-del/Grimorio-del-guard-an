import '../../core/constants/app_constants.dart';
import '../models/task_model.dart';
import '../services/local_storage_service.dart';

class TaskRepository {
  final LocalStorageService _storage = LocalStorageService();

  // Obtener todas las tareas
  List<TaskModel> getTasks() {
    final List<String>? data = _storage.getStringList(AppConstants.keyTasks);
    
    if (data != null) {
      return data.map((item) => TaskModel.fromJson(item)).toList();
    }
    return [];
  }

  // Guardar la lista completa de tareas
  Future<void> saveTasks(List<TaskModel> tasks) async {
    final List<String> data = tasks.map((task) => task.toJson()).toList();
    await _storage.setStringList(AppConstants.keyTasks, data);
  }
}