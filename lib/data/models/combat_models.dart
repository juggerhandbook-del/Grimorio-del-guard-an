// lib/data/models/combat_models.dart

enum SlotType { attack, defense, heal }

class CombatDie {
  final String id;
  int value;
  bool isUsed;

  CombatDie({required this.id, required this.value, this.isUsed = false});
}

class CombatSlot {
  final SlotType type;
  final String label;
  final int? minVal;
  CombatDie? assignedDie;

  CombatSlot({required this.type, required this.label, this.minVal});

  int getEffectValue() => assignedDie?.value ?? 0;
}

class EnemyEntity {
  final String name;
  final String assetPath;
  int hp;
  final int maxHp;
  final int attackPower;
  final int xpReward;
  final bool isBoss; // <--- NUEVO CAMPO: Identifica si es Jefe

  EnemyEntity({
    required this.name,
    required this.assetPath,
    required this.hp,
    required this.attackPower,
    required this.xpReward,
    this.isBoss = false, // <--- Por defecto es falso
  }) : maxHp = hp;
}