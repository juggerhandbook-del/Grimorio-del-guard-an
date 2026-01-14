import 'dart:convert';

class ProjectItem {
  String id;
  String title;
  String description; // ¡NUEVO! Descripción para cada tarea/capítulo.
  bool isCompleted;
  List<ProjectItem> subtasks; // ¡NUEVO! Lista recursiva para las subtareas/versos.

  ProjectItem({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    List<ProjectItem>? subtasks, // Se acepta una lista opcional
  }) : subtasks = subtasks ?? []; // Si es nula, se inicializa como lista vacía.

  // --- SERIALIZACIÓN RECURSIVA ---

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description, // Serializamos la descripción
      'isCompleted': isCompleted,
      // ¡CLAVE! Convertimos cada subtarea a un mapa también.
      'subtasks': subtasks.map((subtask) => subtask.toMap()).toList(),
    };
  }

  factory ProjectItem.fromMap(Map<String, dynamic> map) {
    return ProjectItem(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '', // Deserializamos la descripción
      isCompleted: map['isCompleted'] ?? false,
      // ¡CLAVE! Reconstruimos la lista de subtareas a partir de la lista de mapas.
      subtasks: List<ProjectItem>.from(
        (map['subtasks'] ?? []).map((subtaskMap) => ProjectItem.fromMap(subtaskMap)),
      ),
    );
  }
}

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final List<ProjectItem> items; // Estos son los "Capítulos" principales
  final DateTime createdAt;
  final String? associatedStat;

  ProjectModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.items,
    required this.createdAt,
    this.associatedStat,
  });

  // ¡MODIFICADO! El cálculo de progreso ahora debe ser recursivo para ser preciso.
  double get progress {
    if (items.isEmpty) return 0.0;
    
    // Función interna para contar todas las tareas "hoja" (las que no tienen subtareas)
    int countLeafTasks(List<ProjectItem> tasks) {
      int count = 0;
      for (var task in tasks) {
        if (task.subtasks.isEmpty) {
          count++; // Es una tarea final, la contamos.
        } else {
          count += countLeafTasks(task.subtasks); // Si tiene subtareas, contamos las de adentro.
        }
      }
      return count;
    }

    // Función interna para contar las tareas "hoja" completadas
    int countCompletedLeafTasks(List<ProjectItem> tasks) {
      int count = 0;
      for (var task in tasks) {
        if (task.subtasks.isEmpty) {
          if (task.isCompleted) {
            count++;
          }
        } else {
          count += countCompletedLeafTasks(task.subtasks);
        }
      }
      return count;
    }

    final total = countLeafTasks(items);
    if (total == 0) return 0.0; // Evita división por cero si solo hay "carpetas"
    
    final completed = countCompletedLeafTasks(items);
    return completed / total;
  }
  
  // La serialización de ProjectModel no cambia, porque ya delega
  // la serialización de 'items' al método 'toMap' de ProjectItem. Magia.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'items': items.map((x) => x.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'associatedStat': associatedStat,
    };
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      items: List<ProjectItem>.from(
        (map['items'] ?? []).map((x) => ProjectItem.fromMap(x)),
      ),
      createdAt: DateTime.parse(map['createdAt']),
      associatedStat: map['associatedStat'],
    );
  }

  String toJson() => json.encode(toMap());
  factory ProjectModel.fromJson(String source) => ProjectModel.fromMap(json.decode(source));
}