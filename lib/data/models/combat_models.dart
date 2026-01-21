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

  EnemyEntity({
    required this.name,
    required this.assetPath,
    required this.hp,
    required this.attackPower,
    required this.xpReward,
  }) : maxHp = hp;
}