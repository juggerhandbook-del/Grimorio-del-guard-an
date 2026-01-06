import 'task_model.dart';

class Project {
  String title;
  String description;
  DateTime deadline;
  List<Task> tasks;
  bool isCompleted;

  Project({
    required this.title,
    required this.description,
    required this.deadline,
    List<Task>? tasks,
    this.isCompleted = false,
  }) : tasks = tasks ?? [];

  double get progress {
    if (tasks.isEmpty) return 0.0;
    int done = tasks.where((t) => t.isCompleted).length;
    return done / tasks.length;
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'isCompleted': isCompleted,
      };

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      title: json['title'],
      description: json['description'],
      deadline: DateTime.parse(json['deadline']),
      tasks: (json['tasks'] as List?)
              ?.map((x) => Task.fromJson(x))
              .toList()
              .cast<Task>() ??
          [],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}