import 'dart:convert';

class CharacterModel {
  final String name;
  final String totemClass; // 'Lobo', 'Oso', 'Búho', etc.
  int level;
  double currentXp;
  double maxXp;
  int currentHp;
  int maxHp;
  int orbs; // Moneda para desbloquear mapa

  CharacterModel({
    required this.name,
    required this.totemClass,
    this.level = 1,
    this.currentXp = 0.0,
    this.maxXp = 100.0,
    this.currentHp = 100,
    this.maxHp = 100,
    this.orbs = 0,
  });

  // Convertir Objeto -> Mapa (para JSON)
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
    };
  }

  // Convertir Mapa -> Objeto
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
    );
  }

  // Helpers para JSON String
  String toJson() => json.encode(toMap());
  factory CharacterModel.fromJson(String source) => CharacterModel.fromMap(json.decode(source));
}