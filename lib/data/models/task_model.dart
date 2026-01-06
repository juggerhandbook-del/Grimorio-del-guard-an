enum TaskPriority { low, medium, high }

class Subtask {
  String title;
  bool isCompleted;

  Subtask({required this.title, this.isCompleted = false});

  Map<String, dynamic> toJson() => {'title': title, 'isCompleted': isCompleted};
  factory Subtask.fromJson(Map<String, dynamic> json) =>
      Subtask(title: json['title'], isCompleted: json['isCompleted']);
}

class Task {
  String title;
  String category;
  bool isCompleted;
  bool isFailed;
  String? time;
  int? durationMinutes;
  DateTime? deadline;
  String? description;
  TaskPriority priority;
  DateTime? completedDate;
  String? recurringId;
  List<int>? repeatDays;
  List<Subtask> subtasks;

  Task({
    required this.title,
    required this.category,
    this.isCompleted = false,
    this.isFailed = false,
    this.time,
    this.durationMinutes,
    this.deadline,
    this.description,
    this.priority = TaskPriority.medium,
    this.completedDate,
    this.recurringId,
    this.repeatDays,
    List<Subtask>? subtasks,
  }) : subtasks = subtasks ?? [];

  int get xpReward {
    switch (priority) {
      case TaskPriority.low: return 5;
      case TaskPriority.medium: return 10;
      case TaskPriority.high: return 30;
    }
  }

  int get hpPenalty {
    switch (priority) {
      case TaskPriority.low: return 5;
      case TaskPriority.medium: return 10;
      case TaskPriority.high: return 25;
    }
  }

  int get colorValue {
    switch (priority) {
      case TaskPriority.low: return 0xFF4CAF50;
      case TaskPriority.medium: return 0xFFFF9800;
      case TaskPriority.high: return 0xFFF44336;
    }
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'isCompleted': isCompleted,
        'isFailed': isFailed,
        'time': time,
        'durationMinutes': durationMinutes,
        'deadline': deadline?.toIso8601String(),
        'description': description,
        'priority': priority.index,
        'completedDate': completedDate?.toIso8601String(),
        'recurringId': recurringId,
        'repeatDays': repeatDays,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'],
      category: json['category'],
      isCompleted: json['isCompleted'],
      isFailed: json['isFailed'] ?? false,
      time: json['time'],
      durationMinutes: json['durationMinutes'],
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      description: json['description'],
      priority: json['priority'] != null
          ? TaskPriority.values[json['priority']]
          : TaskPriority.medium,
      completedDate: json['completedDate'] != null
          ? DateTime.parse(json['completedDate'])
          : null,
      recurringId: json['recurringId'],
      repeatDays: json['repeatDays'] != null
          ? List<int>.from(json['repeatDays'])
          : null,
      subtasks: json['subtasks'] != null
          ? List<Subtask>.from((json['subtasks'] as List).map((x) => Subtask.fromJson(x)))
          : [],
    );
  }
}