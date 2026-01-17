// lib/logic/game_provider.dart

import 'dart:math';
// --- CORRECCIÓN DE IMPORTACIÓN AMBIGUA ---
// Importamos 'dart:developer' con el prefijo 'dev'.
// Ahora para usar su función 'log', debemos escribir 'dev.log'.
import 'dart:developer' as dev; 
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_helpers.dart';
import '../data/models/character_model.dart';
import '../data/models/map_tile_model.dart';
import '../data/repositories/character_repository.dart';
import '../data/repositories/map_repository.dart';

enum ExplorationCostMode {
  conqueror,
  cautious,
  hoarder,
}

class GameProvider extends ChangeNotifier {
  final CharacterRepository _characterRepo = CharacterRepository();
  final MapRepository _mapRepo = MapRepository();

  CharacterModel? _character;
  CharacterModel? get character => _character;
  bool get hasCharacter => _character != null;

  List<List<MapTileModel>> _mapGrid = [];
  List<List<MapTileModel>> get mapGrid => _mapGrid;

  bool _isMapLoading = true;
  bool get isMapLoading => _isMapLoading;

  Future<void> loadCharacter() async {
    _character = _characterRepo.getCharacter();
    if (_character != null) {
      await _loadMapState();
    }
    notifyListeners();
  }

  Future<void> createCharacter(String name, String totemClass) async {
    int baseHp = 100;
    switch (totemClass) {
      case 'Oso': baseHp = 150; break;
      case 'Búho': baseHp = 80; break;
      case 'Escarabajo': baseHp = 120; break;
      case 'Lobo': default: baseHp = 100; break;
    }
    _character = CharacterModel(name: name, totemClass: totemClass, maxHp: baseHp, currentHp: baseHp, maxXp: AppConstants.defaultMaxXp);
    
    await _generateNewMap();
    await save();
  }

  Future<void> _generateNewMap() async {
    final matrix = await _mapRepo.generateMapMatrix();
    
    _mapGrid = List.generate(
      MapRepository.mapSize, (y) => List.generate(MapRepository.mapSize, (x) {
        final typeCode = matrix[y][x];
        return MapTileModel(x: x, y: y, type: _mapTypeCodeToEnum(typeCode));
      })
    );
    
    try {
      final startTile = _mapGrid.expand((row) => row).firstWhere((tile) => tile.type == TileType.startFloor);
      startTile.isVisible = true;
      _revealAdjacentTiles(startTile.x, startTile.y);
    } catch (e, stackTrace) {
      // --- CORRECCIÓN: Usamos dev.log ---
      dev.log(
        "Error: No se encontró la loseta 'startFloor' en el mapa generado.",
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _loadMapState() async {
    _isMapLoading = true;
    notifyListeners();
    await _generateNewMap();
    _isMapLoading = false;
    notifyListeners();
  }
  
  void exploreTile(int x, int y) {
    if (_character == null) return;
    
    final cost = getExplorationCost(x, y);
    if (_character!.orbs >= cost) {
      _character!.orbs -= cost;
      _mapGrid[y][x].isVisible = true;
      notifyListeners();
      save();
    } else {
      // --- CORRECCIÓN: Usamos dev.log ---
      dev.log("Orbes insuficientes para explorar. Necesitas $cost.");
    }
  }
  
  Future<void> resetMapState() async {
    await _generateNewMap();
    notifyListeners();
  }

  int getExplorationCost(int x, int y) {
    switch (_character?.costMode ?? ExplorationCostMode.conqueror) {
      case ExplorationCostMode.conqueror: return _calculateConquerorCost();
      case ExplorationCostMode.cautious: return _calculateCautiousCost(x, y);
      case ExplorationCostMode.hoarder: return _calculateHoarderCost();
    }
  }

  int _calculateConquerorCost() {
    const int costeBase = 3;
    const int factorDeExpansion = 10;
    final int losetasReveladas = _countVisibleTiles(); 
    return costeBase + (losetasReveladas / factorDeExpansion).floor();
  }

  int _calculateCautiousCost(int x, int y) {
    const int costeMaximo = 20;
    const int factorDeSeguridad = 3;
    final int adyacentesVisibles = _countVisibleAdjacentTiles(x, y);
    final cost = costeMaximo - (adyacentesVisibles * factorDeSeguridad);
    return max(1, cost);
  }

  int _calculateHoarderCost() {
    const int costeMinimo = 5;
    const double factorDeRiqueza = 0.1;
    final int orbesActuales = _character?.orbs ?? 0;
    return costeMinimo + (orbesActuales * factorDeRiqueza).floor();
  }

  void addOrbs(int amount) {
    if (_character == null) return;
    _character!.orbs += amount;
    notifyListeners();
  }
  
  void checkAndUpdateDailyStreak() {
    if (_character == null) return;
    
    final now = DateTime.now();
    if (!DateHelpers.isSameDay(now, _character!.lastCompletionDate)) {
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateHelpers.isSameDay(yesterday, _character!.lastCompletionDate)) {
        _character!.dailyStreak++;
      } else {
        _character!.dailyStreak = 1;
      }
      _character!.lastCompletionDate = now;
    }
  }

  void gainXp(double amount) {
    if (_character == null) return;
    _character!.currentXp += amount;
    if (_character!.currentXp >= _character!.maxXp) {
      _levelUp();
    }
    save();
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
    }
    save();
  }

  bool spendOrbs(int amount) {
    if (_character == null || _character!.orbs < amount) return false;
    _character!.orbs -= amount;
    save();
    return true;
  }
  
  Future<void> save() async {
    if (_character != null) {
      await _characterRepo.saveCharacter(_character!);
      notifyListeners();
    }
  }
  
  Future<void> deleteCharacter() async {
    await _characterRepo.deleteCharacter();
    _character = null;
    notifyListeners();
  }

  int _countVisibleTiles() {
    if (_mapGrid.isEmpty) return 0;
    return _mapGrid.expand((row) => row).where((tile) => tile.isVisible).length;
  }

  int _countVisibleAdjacentTiles(int cx, int cy) {
    int count = 0;
    for (int y = max(0, cy - 1); y <= min(MapRepository.mapSize - 1, cy + 1); y++) {
      for (int x = max(0, cx - 1); x <= min(MapRepository.mapSize - 1, cx + 1); x++) {
        if ((x != cx || y != cy) && _mapGrid[y][x].isVisible) {
          count++;
        }
      }
    }
    return count;
  }
  
  void _revealAdjacentTiles(int cx, int cy) {
    for (int y = max(0, cy - 1); y <= min(MapRepository.mapSize - 1, cy + 1); y++) {
      for (int x = max(0, cx - 1); x <= min(MapRepository.mapSize - 1, cx + 1); x++) {
        _mapGrid[y][x].isVisible = true;
      }
    }
  }

  TileType _mapTypeCodeToEnum(String typeCode) {
    switch (typeCode) {
      case MapRepository.tDungeon: return TileType.dungeon;
      case MapRepository.tTavern: return TileType.tavern;
      case MapRepository.tBossStart: return TileType.boss;
      case MapRepository.tHeroStart: return TileType.startFloor;
      case MapRepository.tEnemyStart: return TileType.enemy;
      case MapRepository.tDecoration: return TileType.decoration;
      default: return TileType.plains;
    }
  }
}