// lib/data/models/character_model.dart

import 'dart:convert';
import 'dart:math';
// Importamos el nuevo enum para poder usarlo
import '../../logic/game_provider.dart'; // ¡IMPORTANTE! Asumimos que el enum estará en GameProvider.

class CharacterModel {
  final String name;
  final String totemClass;
  int level;
  double currentXp;
  double maxXp;
  int currentHp;
  int maxHp;
  int orbs;
  final Map<String, int> stats;

  // --- NUEVOS CAMPOS PARA ECONOMÍA Y PROGRESIÓN ---
  int dailyStreak;
  DateTime lastCompletionDate;
  ExplorationCostMode costMode;

  CharacterModel({
    required this.name,
    required this.totemClass,
    this.level = 1,
    this.currentXp = 0.0,
    this.maxXp = 100.0,
    this.currentHp = 100,
    this.maxHp = 100,
    this.orbs = 0,
    Map<String, int>? initialStats,
    // Valores por defecto para los nuevos campos
    this.dailyStreak = 0,
    DateTime? initialDate, // Usamos un parámetro opcional para la carga
    this.costMode = ExplorationCostMode.conqueror,
  }) : stats = initialStats ?? _getBaseStatsForClass(totemClass),
       lastCompletionDate = initialDate ?? DateTime.now().subtract(const Duration(days: 1)) {
    if (initialStats == null) {
      _updateMaxHpBasedOnCon();
    }
  }

  static Map<String, int> _getBaseStatsForClass(String totemClass) {
    // ... (sin cambios aquí)
    switch (totemClass) {
      case 'Oso': return {'FUE': 15, 'DES': 8, 'CON': 14, 'INT': 10, 'SAB': 12, 'CAR': 9};
      case 'Lobo': return {'FUE': 12, 'DES': 15, 'CON': 12, 'INT': 10, 'SAB': 14, 'CAR': 10};
      case 'Búho': return {'FUE': 8, 'DES': 12, 'CON': 10, 'INT': 15, 'SAB': 14, 'CAR': 9};
      case 'Zorro': return {'FUE': 9, 'DES': 14, 'CON': 10, 'INT': 12, 'SAB': 10, 'CAR': 15};
      case 'Escarabajo': return {'FUE': 14, 'DES': 9, 'CON': 15, 'INT': 8, 'SAB': 12, 'CAR': 10};
      default: return {'FUE': 10, 'DES': 10, 'CON': 10, 'INT': 10, 'SAB': 10, 'CAR': 10};
    }
  }
  
  int getModifier(String statName) {
    final statValue = stats[statName] ?? 10;
    return (statValue - 10) ~/ 2;
  }
  
  void _updateMaxHpBasedOnCon() {
    int conModifier = getModifier('CON');
    maxHp = 80 + (conModifier * 10) + (level * 10);
    currentHp = min(currentHp, maxHp);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'totemClass': totemClass,
      'level': level,
      'currentXp': currentXp,
      'maxXp': maxXp,
      'currentHp': currentHp,
      'maxHp': maxHp,
      'orbs': orbs,
      'stats': stats,
      // --- AÑADIDOS A LA SERIALIZACIÓN ---
      'dailyStreak': dailyStreak,
      'lastCompletionDate': lastCompletionDate.toIso8601String(),
      'costMode': costMode.name, // Guardamos el nombre del enum
    };
  }

  factory CharacterModel.fromMap(Map<String, dynamic> map) {
    return CharacterModel(
      name: map['name'] ?? 'Guardián',
      totemClass: map['totemClass'] ?? 'Lobo',
      level: map['level'] ?? 1,
      currentXp: map['currentXp']?.toDouble() ?? 0.0,
      maxXp: map['maxXp']?.toDouble() ?? 100.0,
      currentHp: map['currentHp'] ?? 100,
      maxHp: map['maxHp'] ?? 100,
      orbs: map['orbs'] ?? 0,
      initialStats: map['stats'] != null ? Map<String, int>.from(map['stats']) : null,
      // --- AÑADIDOS A LA DESERIALIZACIÓN ---
      dailyStreak: map['dailyStreak'] ?? 0,
      initialDate: map['lastCompletionDate'] != null
          ? DateTime.parse(map['lastCompletionDate'])
          : null,
      costMode: ExplorationCostMode.values.firstWhere(
        (e) => e.name == map['costMode'],
        orElse: () => ExplorationCostMode.conqueror, // Valor por defecto seguro
      ),
    );
  }

  String toJson() => json.encode(toMap());
  factory CharacterModel.fromJson(String source) => CharacterModel.fromMap(json.decode(source));
}