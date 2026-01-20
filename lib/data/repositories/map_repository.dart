import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class MapRepository {
  static const int mapSize = 25;
  
  // Identificadores públicos
  static const String tGrass = 'grass';
  static const String tHeroStart = 'hero_start';
  static const String tBossStart = 'boss_start';
  static const String tEnemyStart = 'enemy_start';
  static const String tDungeon = 'dungeon';
  static const String tTavern = 'tavern';
  static const String tDecoration = 'decoration';

  // Claves privadas para persistencia
  static const String _unlockedTilesKey = 'unlocked_tiles';
  static const String _mapSeedKey = 'map_seed'; // NUEVA CLAVE

  /// Genera la matriz.
  /// Si [seed] es null, busca una guardada. Si no hay, crea una nueva.
  Future<List<List<String>>> generateMapMatrix({int? seed}) async {
    int usedSeed = seed ?? await _getOrGenerateSeed();
    
    int totalCells = mapSize * mapSize;
    int fixedEntities = 1 + 1 + 1 + 1 + 5; 
    int decoCount = 40; 
    int grassCount = totalCells - fixedEntities - decoCount;

    List<String> tileBag = [];
    tileBag.add(tHeroStart);
    tileBag.add(tBossStart);
    tileBag.add(tTavern);
    tileBag.add(tDungeon);
    for (int i = 0; i < 5; i++) tileBag.add(tEnemyStart);
    for (int i = 0; i < decoCount; i++) tileBag.add(tDecoration);
    for (int i = 0; i < grassCount; i++) tileBag.add(tGrass);

    final rng = Random(usedSeed);
    tileBag.shuffle(rng);

    List<List<String>> matrix = [];
    int index = 0;
    for (int y = 0; y < mapSize; y++) {
      List<String> row = [];
      for (int x = 0; x < mapSize; x++) {
        row.add(tileBag[index]);
        index++;
      }
      matrix.add(row);
    }
    return matrix;
  }

  /// Obtiene la semilla actual o genera una nueva y la guarda.
  Future<int> _getOrGenerateSeed() async {
    final prefs = await SharedPreferences.getInstance();
    int? savedSeed = prefs.getInt(_mapSeedKey);
    
    if (savedSeed != null) {
      return savedSeed;
    } else {
      int newSeed = Random().nextInt(1000000);
      await prefs.setInt(_mapSeedKey, newSeed);
      return newSeed;
    }
  }

  Future<Set<String>> loadUnlockedTiles() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_unlockedTilesKey);
    return saved?.toSet() ?? {};
  }

  Future<void> unlockTile(int x, int y) async {
    final prefs = await SharedPreferences.getInstance();
    final Set<String> current = await loadUnlockedTiles();
    // Desbloqueamos la casilla y sus vecinas (Cruz)
    current.add("$x,$y");
    current.add("${x+1},$y");
    current.add("${x-1},$y");
    current.add("$x,${y+1}");
    current.add("$x,${y-1}");
    await prefs.setStringList(_unlockedTilesKey, current.toList());
  }

  /// Resetea TODO: Niebla y la Semilla del mapa (Generará uno nuevo la próxima vez).
  Future<void> resetMapData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_unlockedTilesKey);
    await prefs.remove(_mapSeedKey); // Borramos la semilla para que se genere otro mundo
  }
}