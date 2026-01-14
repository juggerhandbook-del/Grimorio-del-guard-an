import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/models/character_model.dart';
import '../data/repositories/character_repository.dart';

class GameProvider extends ChangeNotifier {
  final CharacterRepository _repository = CharacterRepository();

  CharacterModel? _character;
  CharacterModel? get character => _character;

  bool get hasCharacter => _character != null;

  Future<void> loadCharacter() async {
    _character = _repository.getCharacter();
    notifyListeners();
  }

  Future<void> createCharacter(String name, String totemClass) async {
    int baseHp = 100;

    switch (totemClass) {
      case 'Oso':
        baseHp = 150;
        break;
      case 'Búho':
        baseHp = 80;
        break;
      case 'Escarabajo':
        baseHp = 120;
        break;
      case 'Lobo':
      default:
        baseHp = 100;
        break;
    }

    _character = CharacterModel(
      name: name,
      totemClass: totemClass,
      maxHp: baseHp,
      currentHp: baseHp,
      maxXp: AppConstants.defaultMaxXp,
    );

    await _save();
  }

  void gainXp(double amount) {
    if (_character == null) return;
    _character!.currentXp += amount;
    if (_character!.currentXp >= _character!.maxXp) {
      _levelUp();
    }
    _save();
  }

  void _levelUp() {
    if (_character == null) return;
    _character!.currentXp -= _character!.maxXp;
    _character!.level++;

    _character!.maxXp = _character!.maxXp * AppConstants.levelUpXpMultiplier;

    _character!.maxHp += 10;
    _character!.currentHp = _character!.maxHp;
    _character!.orbs += AppConstants.orbsPerLevel;
  }

  void takeDamage(int amount) {
    if (_character == null) return;
    _character!.currentHp -= amount;
    if (_character!.currentHp <= 0) {
      _character!.currentHp = 0;
      // TODO: Implementar lógica de "Muerte"
    }
    _save();
  }

  bool spendOrbs(int amount) {
    if (_character == null || _character!.orbs < amount) return false;
    _character!.orbs -= amount;
    _save();
    return true;
  }

  Future<void> _save() async {
    if (_character != null) {
      await _repository.saveCharacter(_character!);
      notifyListeners();
    }
  }

  Future<void> deleteCharacter() async {
    await _repository.deleteCharacter();
    _character = null;
    notifyListeners();
  }
}
