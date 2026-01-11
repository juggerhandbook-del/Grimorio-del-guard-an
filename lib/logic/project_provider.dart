import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/project_model.dart';
import '../data/services/local_storage_service.dart';

class ProjectProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  final Uuid _uuid = const Uuid();
  static const String _key = 'guardian_projects_data';

  List<ProjectModel> _projects = [];
  List<ProjectModel> get projects => _projects;

  void loadProjects() {
    final List<String>? data = _storage.getStringList(_key);
    if (data != null) {
      _projects = data.map((item) => ProjectModel.fromJson(item)).toList();
      notifyListeners();
    }
  }

  // Crear Gesta
  Future<void> addProject(String title, String description) async {
    final newProject = ProjectModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      items: [],
      createdAt: DateTime.now(),
    );
    _projects.add(newProject);

    // --- MEJORA: Notificamos inmediatamente a la UI ---
    notifyListeners();
    await _save(); // Guardamos en segundo plano
  }

  // Agregar Sub-misión a una Gesta
  Future<void> addProjectItem(String projectId, String itemTitle) async {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      _projects[index].items.add(ProjectItem(
        id: _uuid.v4(),
        title: itemTitle,
      ));
      notifyListeners();
      await _save();
    }
  }

  // Completar Sub-misión
  Future<void> toggleItem(String projectId, String itemId) async {
    final pIndex = _projects.indexWhere((p) => p.id == projectId);
    if (pIndex != -1) {
      final iIndex = _projects[pIndex].items.indexWhere((i) => i.id == itemId);
      if (iIndex != -1) {
        _projects[pIndex].items[iIndex].isCompleted = !_projects[pIndex].items[iIndex].isCompleted;
        notifyListeners();
        await _save();
      }
    }
  }

  // Borrar Gesta
  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);

    // --- MEJORA: Notificamos inmediatamente a la UI ---
    notifyListeners();
    await _save(); // Guardamos en segundo plano
  }

  Future<void> _save() async {
    final data = _projects.map((p) => p.toJson()).toList();
    await _storage.setStringList(_key, data);
    // Ya no es necesario notificar aquí
  }
}