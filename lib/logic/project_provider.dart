import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/project_model.dart';
import '../data/repositories/project_repository.dart';

class ProjectProvider extends ChangeNotifier {
  final ProjectRepository _repository = ProjectRepository();
  final Uuid _uuid = const Uuid();

  List<ProjectModel> _projects = [];
  List<ProjectModel> get projects => _projects;
  bool isLoading = false;

  Future<void> loadProjects() async {
    isLoading = true; notifyListeners();
    _projects = await _repository.loadProjects();
    isLoading = false; notifyListeners();
  }

  Future<void> _save() async => await _repository.saveProjects(_projects);

  // --- GESTIÓN DE PROYECTOS (SAGAS) ---
  Future<void> addProject({required String title, String description = '', String? associatedStat}) async {
    final newProject = ProjectModel(id: _uuid.v4(), title: title, description: description, items: [], createdAt: DateTime.now(), associatedStat: associatedStat);
    _projects.add(newProject);
    notifyListeners(); await _save();
  }
  
  Future<void> deleteProject(String projectId) async {
    _projects.removeWhere((project) => project.id == projectId);
    notifyListeners(); await _save();
  }

  // --- HECHIZOS DE ITEMS Y SUBTAREAS ---
  Future<void> addProjectItem(String projectId, {required String title, String description = '', DateTime? deadline}) async {
    try {
      final project = _projects.firstWhere((p) => p.id == projectId);
      final newItem = ProjectItem(
        id: _uuid.v4(), 
        title: title, 
        description: description,
        deadline: deadline // Guardamos la fecha límite
      );
      project.items.add(newItem);
      notifyListeners(); await _save();
    } catch (e) { /* Error handling */ }
  }

  Future<void> addSubtask({required String parentItemId, required String title, String description = '', DateTime? deadline}) async {
    final newSubtask = ProjectItem(
      id: _uuid.v4(), 
      title: title, 
      description: description,
      deadline: deadline // Guardamos la fecha límite
    );
    for (var project in _projects) {
      var (parentItem, _) = _findItemRecursive(parentItemId, project.items);
      if (parentItem != null) {
        parentItem.subtasks.add(newSubtask);
        notifyListeners(); await _save();
        return;
      }
    }
  }
  
  Future<void> updateProjectItem(String itemId, {required String newTitle, required String newDescription, DateTime? newDeadline}) async {
    for (var project in _projects) {
      var (itemToUpdate, _) = _findItemRecursive(itemId, project.items);
      if (itemToUpdate != null) {
        itemToUpdate.title = newTitle; 
        itemToUpdate.description = newDescription;
        if (newDeadline != null) itemToUpdate.deadline = newDeadline; // Actualizar fecha si se pasa
        notifyListeners(); await _save();
        return;
      }
    }
  }

  Future<void> deleteProjectItem(String itemId) async {
    bool itemWasRemoved = false;
    for (var project in _projects) {
      if (_removeItemRecursive(itemId, project.items)) {
        itemWasRemoved = true;
        break;
      }
    }
    if (itemWasRemoved) { notifyListeners(); await _save(); }
  }
  
  Future<void> toggleItemCompletion(String itemId) async {
    for (var project in _projects) {
      var (itemToToggle, _) = _findItemRecursive(itemId, project.items);
      if (itemToToggle != null) {
        if (itemToToggle.subtasks.isNotEmpty) return; // Solo hojas
        
        itemToToggle.isCompleted = !itemToToggle.isCompleted;
        
        // --- LÓGICA DE TIEMPO ---
        if (itemToToggle.isCompleted) {
          itemToToggle.completedAt = DateTime.now();
        } else {
          itemToToggle.completedAt = null;
        }
        // ------------------------

        _checkParentCompletion(project.items);
        notifyListeners(); await _save();
        return;
      }
    }
  }

  Future<void> updateMindMap(String projectId, {required List<MindMapNodeModel> nodes, required List<MindMapEdgeModel> edges}) async {
    try {
      final index = _projects.indexWhere((p) => p.id == projectId);
      if (index == -1) return;
      final oldProject = _projects[index];
      final updatedProject = ProjectModel(id: oldProject.id, title: oldProject.title, description: oldProject.description, items: oldProject.items, createdAt: oldProject.createdAt, associatedStat: oldProject.associatedStat, mindMapNodes: nodes, mindMapEdges: edges);
      _projects[index] = updatedProject;
      notifyListeners(); await _save();
    } catch (e) { /* Error handling */ }
  }

  // --- ESTADÍSTICAS ---
  // Recorre todos los proyectos y devuelve un mapa de fechas de finalización para el Heatmap
  Map<DateTime, int> getProjectHeatMapData() {
    Map<DateTime, int> data = {};
    
    void countRecursive(List<ProjectItem> items) {
      for (var item in items) {
        if (item.isCompleted && item.completedAt != null) {
          // Normalizamos la fecha (solo año, mes, día)
          final dateKey = DateTime(item.completedAt!.year, item.completedAt!.month, item.completedAt!.day);
          data[dateKey] = (data[dateKey] ?? 0) + 1;
        }
        countRecursive(item.subtasks);
      }
    }

    for (var project in _projects) {
      countRecursive(project.items);
    }
    return data;
  }

  // --- HECHIZOS AUXILIARES PRIVADOS ---
  (ProjectItem?, List<ProjectItem>?) _findItemRecursive(String itemId, List<ProjectItem> list) {
    for (var item in list) {
      if (item.id == itemId) return (item, list);
      var found = _findItemRecursive(itemId, item.subtasks);
      if (found.$1 != null) return found;
    }
    return (null, null);
  }
  
  bool _removeItemRecursive(String itemId, List<ProjectItem> list) {
    for (int i = 0; i < list.length; i++) {
      if (list[i].id == itemId) { list.removeAt(i); return true; }
      if (_removeItemRecursive(itemId, list[i].subtasks)) return true;
    }
    return false;
  }

  void _checkParentCompletion(List<ProjectItem> list) {
    for (var item in list) {
      if (item.subtasks.isNotEmpty) {
        _checkParentCompletion(item.subtasks);
        bool allCompleted = item.subtasks.every((sub) => sub.isCompleted);
        
        // Si cambia el estado del padre automáticamente
        if (item.isCompleted != allCompleted) {
           item.isCompleted = allCompleted;
           item.completedAt = allCompleted ? DateTime.now() : null;
        }
      }
    }
  }
}