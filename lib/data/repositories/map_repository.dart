import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class MapRepository {
  static const int mapSize = 25;
  
  // Identificadores públicos para que la UI los pueda usar
  static const String tGrass = 'grass';
  static const String tHeroStart = 'hero_start';
  static const String tBossStart = 'boss_start';
  static const String tEnemyStart = 'enemy_start';
  static const String tDungeon = 'dungeon';
  static const String tTavern = 'tavern';
  static const String tDecoration = 'decoration';

  // Clave privada para la persistencia
  static const String _unlockedTilesKey = 'unlocked_tiles';

  /// Genera la matriz. Si pasas [seed], el mapa siempre será igual para ese número.
  Future<List<List<String>>> generateMapMatrix({int? seed}) async {
    int totalCells = mapSize * mapSize;
    int fixedEntities = 1 + 1 + 1 + 1 + 5; // Hero, Boss, Tavern, Dungeon, 5 Enemies
    int decoCount = 40; 
    int grassCount = totalCells - fixedEntities - decoCount;

    List<String> tileBag = [];
    tileBag.add(tHeroStart);
    tileBag.add(tBossStart);
    tileBag.add(tTavern);
    tileBag.add(tDungeon);
    for (int i = 0; i < 5; i++) {
      tileBag.add(tEnemyStart);
    }
    for (int i = 0; i < decoCount; i++) {
      tileBag.add(tDecoration);
    }
    for (int i = 0; i < grassCount; i++) {
      tileBag.add(tGrass);
    }

    final rng = Random(seed);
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

  /// Carga las losetas desbloqueadas desde la persistencia local.
  Future<Set<String>> loadUnlockedTiles() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_unlockedTilesKey);
    return saved?.toSet() ?? {};
  }

  /// Guarda las nuevas losetas desbloqueadas en un patrón de cruz.
  Future<void> unlockTile(int x, int y) async {
    final prefs = await SharedPreferences.getInstance();
    final Set<String> current = await loadUnlockedTiles();
    current.add("$x,$y");
    current.add("${x+1},$y");
    current.add("${x-1},$y");
    current.add("$x,${y+1}");
    current.add("$x,${y-1}");
    await prefs.setStringList(_unlockedTilesKey, current.toList());
  }

  /// NUEVO: Resetea la niebla eliminando la clave de persistencia
  Future<void> resetMapFog() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_unlockedTilesKey);
  }
}