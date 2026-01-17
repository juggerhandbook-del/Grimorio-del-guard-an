import 'dart:convert';

// Enums (sin cambios)
enum TaskType { single, recurring, habit }
enum TaskDifficulty { easy, medium, hard }

class TaskModel {
  final String id;
  String title;
  String description;
  DateTime date;
  
  final TaskType type;
  TaskDifficulty difficulty;
  String? categoryId;
  
  List<int>? recurringDays;
  final String? recurringId;

  int habitTargetCount;
  int habitCurrentCount;

  bool isCompleted;
  final DateTime? completedAt; // <--- CAMPO AÑADIDO: Almacena cuándo se completó la tarea.
  
  String? associatedStat;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    required this.type,
    required this.difficulty,
    this.categoryId,
    this.recurringId,
    this.recurringDays,
    this.habitTargetCount = 1,
    this.habitCurrentCount = 0,
    this.isCompleted = false,
    this.completedAt, // <--- CAMPO AÑADIDO al constructor.
    this.associatedStat,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    TaskType? type,
    TaskDifficulty? difficulty,
    String? categoryId,
    String? recurringId,
    List<int>? recurringDays,
    int? habitTargetCount,
    int? habitCurrentCount,
    bool? isCompleted,
    DateTime? completedAt, // <--- CAMPO AÑADIDO a copyWith.
    String? associatedStat,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      categoryId: categoryId ?? this.categoryId,
      recurringId: recurringId ?? this.recurringId,
      recurringDays: recurringDays ?? this.recurringDays,
      habitTargetCount: habitTargetCount ?? this.habitTargetCount,
      habitCurrentCount: habitCurrentCount ?? this.habitCurrentCount,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt, // <--- CAMPO AÑADIDO a copyWith.
      associatedStat: associatedStat ?? this.associatedStat,
    );
  }

  // --- SERIALIZACIÓN ---
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(), 
      'type': type.name,
      'difficulty': difficulty.name,
      'categoryId': categoryId,
      'recurringId': recurringId,
      'recurringDays': recurringDays,
      'habitTargetCount': habitTargetCount,
      'habitCurrentCount': habitCurrentCount,
      'isCompleted': isCompleted,
      // <--- CAMPO AÑADIDO a la serialización. El `?.` evita errores si es nulo.
      'completedAt': completedAt?.toIso8601String(), 
      'associatedStat': associatedStat,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      date: DateTime.parse(map['date']),
      type: TaskType.values.firstWhere((e) => e.name == map['type'], orElse: () => TaskType.single),
      difficulty: TaskDifficulty.values.firstWhere((e) => e.name == map['difficulty'], orElse: () => TaskDifficulty.medium),
      categoryId: map['categoryId'],
      recurringId: map['recurringId'],
      recurringDays: map['recurringDays'] != null ? List<int>.from(map['recurringDays']) : null,
      habitTargetCount: map['habitTargetCount'] ?? 1,
      habitCurrentCount: map['habitCurrentCount'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
      // <--- CAMPO AÑADIDO a la deserialización. Comprueba si existe antes de intentar parsearlo.
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
      associatedStat: map['associatedStat'], 
    );
  }

  String toJson() => json.encode(toMap());
  factory TaskModel.fromJson(String source) => TaskModel.fromMap(json.decode(source));
}

// CategoryModel (sin cambios)
class CategoryModel {
  final String id;
  final String name;
  final int colorValue;

  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
  });
}