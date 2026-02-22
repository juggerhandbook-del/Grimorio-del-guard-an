// lib/data/models/task_model.dart

import 'dart:convert';

// Enums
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
  int streak; 

  bool isCompleted;
  final DateTime? completedAt;
  
  // 🔥 NUEVO: Fecha en la que el hábito fue forjado en el Grimorio
  final DateTime createdAt; 
  
  String? associatedStat;
  bool hasSpecificTime; 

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
    this.streak = 0, 
    this.isCompleted = false,
    this.completedAt,
    this.associatedStat,
    this.hasSpecificTime = false, 
    DateTime? createdAt, // 🔥 Lo recibimos como opcional
  }) : createdAt = createdAt ?? DateTime.now(); // 🔥 Si no se pasa, es ahora mismo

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
    int? streak, 
    bool? isCompleted,
    DateTime? completedAt,
    String? associatedStat,
    bool? hasSpecificTime,
    DateTime? createdAt, // 🔥 Añadido al copyWith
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
      streak: streak ?? this.streak, 
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      associatedStat: associatedStat ?? this.associatedStat,
      hasSpecificTime: hasSpecificTime ?? this.hasSpecificTime,
      createdAt: createdAt ?? this.createdAt, // 🔥 Mantiene la fecha original
    );
  }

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
      'streak': streak, 
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(), 
      'associatedStat': associatedStat,
      'hasSpecificTime': hasSpecificTime,
      'createdAt': createdAt.toIso8601String(), // 🔥 Guardado en JSON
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
      streak: map['streak'] ?? 0, 
      isCompleted: map['isCompleted'] ?? false,
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
      associatedStat: map['associatedStat'],
      hasSpecificTime: map['hasSpecificTime'] ?? false, 
      // 🔥 MAGIA: Si es un hábito viejo y no tiene createdAt, usa su 'date' original para no perder su historia
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.parse(map['date']),
    );
  }

  String toJson() => json.encode(toMap());
  factory TaskModel.fromJson(String source) => TaskModel.fromMap(json.decode(source));
}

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