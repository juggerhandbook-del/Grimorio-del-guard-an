// lib/logic/game_provider.dart (Versión Completa y Modificada)

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Necesitamos esto para el reseteo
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

    // Al crear un personaje, también creamos el mapa inicial
    await resetMapState();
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

  // ¡NUEVO! HECHIZO PARA REINICIAR EL MUNDO
  /// Restaura el estado del mapa a su configuración inicial.
  /// Se invoca al importar datos para asegurar que el jugador comience en un mundo nuevo.
  Future<void> resetMapState() async {
    final prefs = await SharedPreferences.getInstance();
    // La clave 'revealed_tiles' es la que debemos usar.
    // Creamos un mapa nuevo con solo la loseta central visible.
    await prefs.setStringList('revealed_tiles', ['12,12']);
    // No es necesario notificar a los listeners aquí, ya que la carga del personaje lo hará.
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