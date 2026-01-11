import 'dart:convert';

class ProjectItem {
  String id;
  String title;
  bool isCompleted;

  ProjectItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'isCompleted': isCompleted};
  factory ProjectItem.fromMap(Map<String, dynamic> map) => ProjectItem(
    id: map['id'],
    title: map['title'],
    isCompleted: map['isCompleted'] ?? false,
  );
}

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final List<ProjectItem> items;
  final DateTime createdAt;

  ProjectModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.items,
    required this.createdAt,
  });

  // Calcular progreso (0.0 a 1.0)
  double get progress {
    if (items.isEmpty) return 0.0;
    final completed = items.where((i) => i.isCompleted).length;
    return completed / items.length;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'items': items.map((x) => x.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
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
    );
  }

  String toJson() => json.encode(toMap());
  factory ProjectModel.fromJson(String source) => ProjectModel.fromMap(json.decode(source));
}