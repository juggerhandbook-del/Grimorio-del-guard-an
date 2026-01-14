import 'dart:convert';

// Enums (sin cambios, perfectos como están)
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
  
  String? associatedStat; // ¡NUEVO! Vincula la tarea a 'FUE', 'INT', etc.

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
    this.associatedStat, // Añadido al constructor
  });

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
      'associatedStat': associatedStat, // ¡IMPORTANTE! Añadido a la serialización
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
      // ¡IMPORTANTE! Deserializamos el campo de estadística asociada
      associatedStat: map['associatedStat'], 
    );
  }

  String toJson() => json.encode(toMap());
  factory TaskModel.fromJson(String source) => TaskModel.fromMap(json.decode(source));
}

// CategoryModel no necesita cambios
class CategoryModel {
  final String id;
  final String name;
  final int colorValue; // Guardamos el color como un entero

  // El constructor DEBE tener estos parámetros nombrados y requeridos
  CategoryModel({
    required this.id,
    required this.name,
    required this.colorValue,
  });
}