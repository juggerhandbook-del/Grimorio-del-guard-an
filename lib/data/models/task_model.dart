import 'dart:convert';

// Enums para mantener el código limpio y legible
enum TaskType { single, recurring, habit }
enum TaskDifficulty { easy, medium, hard }

class TaskModel {
  final String id;
  String title;
  String description;
  DateTime date; // Para single/recurring es la fecha, para habit es el día que se trackea
  
  final TaskType type;
  TaskDifficulty difficulty; // <--- CORRECCIÓN: 'final' eliminado
  String? categoryId;      // <--- CORRECCIÓN: 'final' eliminado
  
  // Para Tareas Recurrentes
  final String? recurringId;
  List<int>? recurringDays; // <--- CORRECCIÓN: 'final' eliminado

  // Para Hábitos (simplificado)
  int habitTargetCount;
  int habitCurrentCount;

  bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    required this.type, // El tipo no se cambia, se queda final
    required this.difficulty,
    this.categoryId,
    this.recurringId,
    this.recurringDays,
    this.habitTargetCount = 1,
    this.habitCurrentCount = 0,
    this.isCompleted = false,
  });

  // --- SERIALIZACIÓN (CONVERSIÓN A/DESDE JSON) ---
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
    );
  }

  String toJson() => json.encode(toMap());
  factory TaskModel.fromJson(String source) => TaskModel.fromMap(json.decode(source));
}

// Modelo para las Categorías
class CategoryModel {
  final String id;
  final String name;
  final int colorValue; // Guardamos el color como un entero

  CategoryModel({required this.id, required this.name, required this.colorValue});
}