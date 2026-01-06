import 'package:flutter/material.dart';
import '../data/models/character_model.dart';
import '../data/repositories/character_repository.dart';

class GameProvider extends ChangeNotifier {
  final CharacterRepository _repo = CharacterRepository();
  Character _character = Character();
  bool _isLoading = true;

  Character get character => _character;
  bool get isLoading => _isLoading;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    
    final loaded = await _repo.loadCharacter();
    if (loaded != null) {
      _character = loaded;
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void saveGame() {
    _repo.saveCharacter(_character);
    notifyListeners();
  }

  void createNewCharacter(Character newChar) {
    _character = newChar;
    saveGame();
  }

  void gainXp(int amount) {
    _character.currentXp += amount;
    if (_character.currentXp >= _character.maxXp) {
      _levelUp();
    }
    saveGame();
  }

  void _levelUp() {
    _character.level++;
    _character.currentXp -= _character.maxXp;
    _character.maxXp = (_character.maxXp * 1.2).toInt();
    _character.maxHp += 10;
    _character.hp = _character.maxHp;
    _character.baseAttack += 2;
    _character.baseDefense += 1;
  }

  void takeDamage(int amount) {
    _character.hp = (_character.hp - amount).clamp(0, _character.maxHp);
    saveGame();
  }
  
  void gainOrbs(int amount) {
    _character.movementOrbs += amount;
    saveGame();
  }
  
  // --- AQUÍ ESTABA EL ERROR ---
  // Hemos añadido {bool saveToDisk = true}
  void updatePosition(int row, int col, {bool saveToDisk = true}) {
    _character.savedRow = row;
    _character.savedCol = col;
    
    if (saveToDisk) {
      saveGame();
    }
    // Si saveToDisk es false, actualizamos la memoria pero no notificamos ni guardamos
    // para evitar lag.
  }
}