enum ItemType { weapon, armor, potion, artifact }

class Item {
  String id;
  String name;
  ItemType type;
  int statBonus;
  String description;

  Item({
    required this.id,
    required this.name,
    required this.type,
    required this.statBonus,
    required this.description,
  });

  String get iconAsset {
    switch (type) {
      case ItemType.weapon:
        return '⚔️';
      case ItemType.armor:
        return '🛡️';
      case ItemType.potion:
        return '🧪';
      case ItemType.artifact:
        return '💍';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.index,
        'statBonus': statBonus,
        'description': description,
      };

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      type: ItemType.values[json['type']],
      statBonus: json['statBonus'],
      description: json['description'],
    );
  }
}