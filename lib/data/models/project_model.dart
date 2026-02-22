import 'dart:convert';

class MindMapNodeModel {
  final String id;
  String label;
  double dx;
  double dy;
  final String? projectItemId;

  MindMapNodeModel({
    required this.id, required this.label, required this.dx, required this.dy, this.projectItemId,
  });

  Map<String, dynamic> toMap() => {'id': id, 'label': label, 'dx': dx, 'dy': dy, 'projectItemId': projectItemId};
  factory MindMapNodeModel.fromMap(Map<String, dynamic> map) => MindMapNodeModel(id: map['id'], label: map['label'], dx: map['dx'], dy: map['dy'], projectItemId: map['projectItemId']);
}

class MindMapEdgeModel {
  final String fromNodeId;
  final String toNodeId;

  MindMapEdgeModel({required this.fromNodeId, required this.toNodeId});

  Map<String, dynamic> toMap() => {'from': fromNodeId, 'to': toNodeId};
  factory MindMapEdgeModel.fromMap(Map<String, dynamic> map) => MindMapEdgeModel(fromNodeId: map['from'], toNodeId: map['to']);
}

class ProjectItem {
  String id;
  String title;
  String description;
  bool isCompleted;
  DateTime? deadline;    // NUEVO: Fecha objetivo
  DateTime? completedAt; // NUEVO: Fecha real de finalización
  List<ProjectItem> subtasks;

  ProjectItem({
    required this.id, 
    required this.title, 
    this.description = '', 
    this.isCompleted = false, 
    this.deadline,
    this.completedAt,
    List<ProjectItem>? subtasks,
  }) : subtasks = subtasks ?? [];

  Map<String, dynamic> toMap() => {
    'id': id, 
    'title': title, 
    'description': description, 
    'isCompleted': isCompleted,
    'deadline': deadline?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'subtasks': subtasks.map((subtask) => subtask.toMap()).toList(),
  };

  factory ProjectItem.fromMap(Map<String, dynamic> map) => ProjectItem(
    id: map['id'], 
    title: map['title'], 
    description: map['description'] ?? '',
    isCompleted: map['isCompleted'] ?? false,
    deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
    completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
    subtasks: List<ProjectItem>.from((map['subtasks'] ?? []).map((subtaskMap) => ProjectItem.fromMap(subtaskMap))),
  );
}

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final List<ProjectItem> items;
  final DateTime createdAt;
  final String? associatedStat;
  final List<MindMapNodeModel> mindMapNodes;
  final List<MindMapEdgeModel> mindMapEdges;

  ProjectModel({
    required this.id, required this.title, this.description = '', required this.items,
    required this.createdAt, this.associatedStat,
    List<MindMapNodeModel>? mindMapNodes, List<MindMapEdgeModel>? mindMapEdges,
  }) : mindMapNodes = mindMapNodes ?? [],
       mindMapEdges = mindMapEdges ?? [];

  double get progress {
    if (items.isEmpty) return 0.0;
    int countLeafTasks(List<ProjectItem> tasks) {
      int count = 0;
      for (var task in tasks) { if (task.subtasks.isEmpty) count++; else count += countLeafTasks(task.subtasks); }
      return count;
    }
    int countCompletedLeafTasks(List<ProjectItem> tasks) {
      int count = 0;
      for (var task in tasks) { if (task.subtasks.isEmpty) { if (task.isCompleted) count++; } else { count += countCompletedLeafTasks(task.subtasks); } }
      return count;
    }
    final total = countLeafTasks(items);
    if (total == 0) return 0.0;
    final completed = countCompletedLeafTasks(items);
    return completed / total;
  }
  
  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'description': description,
    'items': items.map((x) => x.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'associatedStat': associatedStat,
    'mindMapNodes': mindMapNodes.map((node) => node.toMap()).toList(),
    'mindMapEdges': mindMapEdges.map((edge) => edge.toMap()).toList(),
  };

  factory ProjectModel.fromMap(Map<String, dynamic> map) => ProjectModel(
    id: map['id'], title: map['title'], description: map['description'] ?? '',
    items: List<ProjectItem>.from((map['items'] ?? []).map((x) => ProjectItem.fromMap(x))),
    createdAt: DateTime.parse(map['createdAt']),
    associatedStat: map['associatedStat'],
    mindMapNodes: List<MindMapNodeModel>.from((map['mindMapNodes'] ?? []).map((x) => MindMapNodeModel.fromMap(x))),
    mindMapEdges: List<MindMapEdgeModel>.from((map['mindMapEdges'] ?? []).map((x) => MindMapEdgeModel.fromMap(x))),
  );

  String toJson() => json.encode(toMap());
  factory ProjectModel.fromJson(String source) => ProjectModel.fromMap(json.decode(source));
}