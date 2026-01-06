import 'item_model.dart'; // Importación vital

class Character {
  String name;
  String charClass;
  String gender;
  DateTime? birthDate;
  DateTime? startDate;
  int level;
  int currentXp;
  int maxXp;
  int hp;
  int maxHp;
  int mana;
  int baseAttack;
  int baseDefense;
  int movementOrbs;
  List<Item> inventory;
  int savedRow;
  int savedCol;

  Character({
    this.name = "Héroe",
    this.charClass = "Aventurero",
    this.gender = "Macho",
    this.birthDate,
    this.startDate,
    this.level = 1,
    this.currentXp = 0,
    this.maxXp = 100,
    this.hp = 100,
    this.maxHp = 100,
    this.mana = 50,
    this.baseAttack = 10,
    this.baseDefense = 5,
    this.movementOrbs = 5,
    List<Item>? inventory,
    this.savedRow = 5,
    this.savedCol = 5,
  }) : inventory = inventory ?? [];

  int get totalAttack {
    int bonus = 0;
    for (var i in inventory) {
      if (i.type == ItemType.weapon) bonus += i.statBonus;
    }
    return baseAttack + bonus;
  }

  int get totalDefense {
    int bonus = 0;
    for (var i in inventory) {
      if (i.type == ItemType.armor) bonus += i.statBonus;
    }
    return baseDefense + bonus;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'charClass': charClass,
        'gender': gender,
        'birthDate': birthDate?.toIso8601String(),
        'startDate': startDate?.toIso8601String(),
        'level': level,
        'currentXp': currentXp,
        'maxXp': maxXp,
        'hp': hp,
        'maxHp': maxHp,
        'mana': mana,
        'attack': baseAttack,
        'defense': baseDefense,
        'movementOrbs': movementOrbs,
        'inventory': inventory.map((i) => i.toJson()).toList(),
        'savedRow': savedRow,
        'savedCol': savedCol,
      };

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      name: json['name'],
      charClass: json['charClass'],
      gender: json['gender'],
      birthDate: json['birthDate'] != null ? DateTime.parse(json['birthDate']) : null,
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      level: json['level'] ?? 1,
      currentXp: json['currentXp'] ?? 0,
      maxXp: json['maxXp'] ?? 100,
      hp: json['hp'] ?? 100,
      maxHp: json['maxHp'] ?? 100,
      mana: json['mana'] ?? 50,
      // Conversión segura de num a int
      baseAttack: (json['attack'] as num?)?.toInt() ?? 10,
      baseDefense: (json['defense'] as num?)?.toInt() ?? 5,
      movementOrbs: (json['movementOrbs'] as num?)?.toInt() ?? 5,
      inventory: json['inventory'] != null
          ? List<Item>.from((json['inventory'] as List).map((x) => Item.fromJson(x)))
          : [],
      savedRow: (json['savedRow'] as num?)?.toInt() ?? 5,
      savedCol: (json['savedCol'] as num?)?.toInt() ?? 5,
    );
  }
}