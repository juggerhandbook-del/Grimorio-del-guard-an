import 'dart:convert';
import 'dart:math'; // Necesario para la subida de nivel

class CharacterModel {
  final String name;
  final String totemClass;
  int level;
  double currentXp;
  double maxXp;
  int currentHp;
  int maxHp;
  int orbs;
  final Map<String, int> stats; // ¡NUEVO! Almacena FUE, DES, CON, etc.

  CharacterModel({
    required this.name,
    required this.totemClass,
    this.level = 1,
    this.currentXp = 0.0,
    this.maxXp = 100.0,
    this.currentHp = 100,
    this.maxHp = 100,
    this.orbs = 0,
    Map<String, int>? initialStats, // Parámetro opcional para la carga desde JSON
  }) : stats = initialStats ?? _getBaseStatsForClass(totemClass) {
     // Lógica para asegurar que los HP se ajustan a la Constitución inicial
     if (initialStats == null) { // Solo en la creación inicial del personaje
        _updateMaxHpBasedOnCon();
     }
  }

  // --- LÓGICA CLAVE DE RPG ---

  // Método privado para asignar stats base según la clase
  static Map<String, int> _getBaseStatsForClass(String totemClass) {
    switch (totemClass) {
      case 'Oso':
        return {'FUE': 15, 'DES': 8, 'CON': 14, 'INT': 10, 'SAB': 12, 'CAR': 9};
      case 'Lobo':
        return {'FUE': 12, 'DES': 15, 'CON': 12, 'INT': 10, 'SAB': 14, 'CAR': 10};
      case 'Búho':
        return {'FUE': 8, 'DES': 12, 'CON': 10, 'INT': 15, 'SAB': 14, 'CAR': 9};
      case 'Zorro':
        return {'FUE': 9, 'DES': 14, 'CON': 10, 'INT': 12, 'SAB': 10, 'CAR': 15};
      case 'Escarabajo':
        return {'FUE': 14, 'DES': 9, 'CON': 15, 'INT': 8, 'SAB': 12, 'CAR': 10};
      default:
        return {'FUE': 10, 'DES': 10, 'CON': 10, 'INT': 10, 'SAB': 10, 'CAR': 10};
    }
  }
  
  // Método de utilidad para obtener el modificador de una estadística
  int getModifier(String statName) {
    final statValue = stats[statName] ?? 10;
    return (statValue - 10) ~/ 2; // División entera en Dart
  }
  
  // Método para actualizar los HP máximos basándose en la Constitución
  void _updateMaxHpBasedOnCon() {
    // Fórmula: 80 base + (Modificador de CON * 10) + (Nivel * 10)
    int conModifier = getModifier('CON');
    maxHp = 80 + (conModifier * 10) + (level * 10);
    // Aseguramos que los HP actuales no superen el nuevo máximo
    currentHp = min(currentHp, maxHp); 
  }


  // --- SERIALIZACIÓN ---
  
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
      'stats': stats, // ¡IMPORTANTE! Añadido a la serialización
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
      // ¡IMPORTANTE! Deserializamos el mapa de stats
      initialStats: map['stats'] != null ? Map<String, int>.from(map['stats']) : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory CharacterModel.fromJson(String source) => CharacterModel.fromMap(json.decode(source));
}